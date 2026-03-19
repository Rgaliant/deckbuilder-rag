class GenerateDeckJob < ApplicationJob
  queue_as :deck_generation

  def perform(generation_request_id)
    gen_request = GenerationRequest.find(generation_request_id)
    return if gen_request.terminal?

    gen_request.start_processing!(job_id)

    params = gen_request.request_params.with_indifferent_access

    # Create a temporary session for the chain
    session = ChatSession.create!(
      status: "active",
      context: { source: "async_generation" }
    )

    # Synthesize a message from params
    message = build_message(params)

    result = Ai::PromptChain.call(session, message)

    # Persist the deck
    deck = persist_deck(result, params)

    gen_request.complete!(deck, {
      card_count: result.built_deck.card_names.size,
      validation_errors: result.validation.errors,
      warnings: result.validation.warnings,
      token_summary: result.token_summary
    })

    Rails.logger.info "GenerateDeckJob: Completed generation_request=#{gen_request.idempotency_key}"
  rescue => e
    gen_request&.fail!(e.message)
    Rails.logger.error "GenerateDeckJob failed: #{e.class} #{e.message}"
    raise
  end

  private

  def build_message(params)
    parts = []
    parts << "Build me a Commander deck"
    parts << "for #{params[:commander]}" if params[:commander].present?
    parts << "at bracket #{params[:bracket]}" if params[:bracket].present?
    if params[:play_styles].present?
      parts << "with #{Array(params[:play_styles]).join(' and ')} strategy"
    end
    parts.join(" ") + "."
  end

  def persist_deck(result, params)
    commander = result.built_deck.commander

    deck = Deck.create!(
      name: "#{commander&.name || 'Commander'} Deck",
      commander_name: commander&.name,
      commander_scryfall_id: commander&.scryfall_id,
      bracket: result.intent.bracket || params[:bracket] || 2,
      color_identity: commander&.color_identity || [],
      play_styles: result.intent.play_styles,
      strategy_notes: result.explanation["strategy_notes"],
      mulligan_guide: result.explanation["mulligan_guide"],
      status: result.validation.valid ? "complete" : "draft",
      metadata: {
        key_synergies: result.explanation["key_synergies"],
        bracket_tips: result.explanation["bracket_tips"],
        validation_warnings: result.validation.warnings
      }
    )

    # Add commander
    if commander
      DeckCard.create!(deck: deck, card: commander, is_commander: true, category: "commander")
    end

    # Add other cards
    id_map = result.candidate_cards.each_with_index.to_h { |card, i| [i + 1, card] }
    categories = result.built_deck.categories

    result.built_deck.card_ids.each do |list_id|
      card = id_map[list_id]
      next unless card

      category = categories.find { |_, names| names.include?(card.name) }&.first || "utility"
      DeckCard.create!(deck: deck, card: card, is_commander: false, category: category)
    end

    deck
  end
end
