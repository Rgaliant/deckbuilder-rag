module Api
  module V1
    class ChatMessagesController < ApplicationController
      before_action :find_session
      before_action :require_api_key, only: [:create]

      def create
        message_text = params.require(:message)

        # Persist user message
        user_msg = @session.chat_messages.create!(role: "user", content: message_text)

        start_time = Process.clock_gettime(Process::CLOCK_MONOTONIC)

        # Run the prompt chain
        result = Ai::PromptChain.call(@session, message_text, api_key: @api_key)

        latency_ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - start_time) * 1000).round

        # Build response text
        response_text = build_response_text(result)

        # Persist assistant message
        assistant_msg = @session.chat_messages.create!(
          role: "assistant",
          content: response_text,
          metadata: {
            tokens_used: result.token_summary[:total_input] + result.token_summary[:total_output],
            latency_ms: latency_ms,
            rag_results: result.candidate_cards.size,
            hallucination_count: result.built_deck.hallucination_count,
            validation_errors: result.validation.errors,
            warnings: result.validation.warnings
          }
        )

        # Record latency for percentile tracking
        Metrics::PercentileStore.record(latency_ms)

        @session.touch_activity!

        render json: {
          message: ChatMessageBlueprint.render_as_hash(assistant_msg),
          deck: build_deck_response(result),
          validation: {
            valid: result.validation.valid,
            errors: result.validation.errors,
            warnings: result.validation.warnings
          },
          token_usage: result.token_summary
        }, status: :created
      end

      def index
        messages = @session.chat_messages.conversation.order(:created_at)
        render json: ChatMessageBlueprint.render_as_json(messages)
      end

      private

      def find_session
        @session = ChatSession.find(params[:chat_session_id])
      end

      def require_api_key
        @api_key = request.headers["X-Api-Key"].presence
        unless @api_key
          render json: { error: "API key required. Provide your Anthropic API key via X-Api-Key header." }, status: :unauthorized
        end
      end

      def build_response_text(result)
        parts = []
        explanation = result.explanation

        parts << explanation["strategy_notes"] if explanation["strategy_notes"].present?

        if result.built_deck.card_names.any?
          parts << "\n**Deck Overview (#{result.built_deck.card_names.size + 1} cards):**"
          commander_name = result.built_deck.commander&.name
          parts << "Commander: #{commander_name}" if commander_name

          if result.built_deck.categories.any?
            parts << "\nKey cards by category:"
            result.built_deck.categories.each do |cat, names|
              parts << "- #{cat.titleize}: #{names.first(3).join(', ')}"
            end
          end
        end

        parts << "\n**Mulligan Guide:** #{explanation['mulligan_guide']}" if explanation["mulligan_guide"].present?
        parts << "\n**Bracket Notes:** #{explanation['bracket_tips']}" if explanation["bracket_tips"].present?

        if result.validation.warnings.any?
          parts << "\n*Notes: #{result.validation.warnings.join('. ')}*"
        end

        parts.join("\n")
      end

      def build_deck_response(result)
        return nil if result.built_deck.card_names.empty?

        id_map = result.candidate_cards.each_with_index.to_h { |card, i| [i + 1, card] }
        selected = result.built_deck.card_ids.map { |id| id_map[id] }.compact

        {
          commander: result.built_deck.commander&.then { |c| CardBlueprint.render_as_hash(c, view: :minimal) },
          cards: CardBlueprint.render_as_json(selected, view: :minimal),
          categories: result.built_deck.categories,
          explanation: result.explanation
        }
      end
    end
  end
end
