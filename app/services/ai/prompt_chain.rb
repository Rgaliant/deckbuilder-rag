module Ai
  class PromptChain
    ChainResult = Data.define(
      :intent, :candidate_cards, :built_deck,
      :validation, :explanation, :token_summary
    )

    def self.call(session, message, api_key: nil)
      new.call(session, message, api_key: api_key)
    end

    def call(session, message, api_key: nil)
      start_time = Process.clock_gettime(Process::CLOCK_MONOTONIC)

      budget = TokenBudgetManager.new
      claude  = ClaudeClient.new(api_key: api_key)

      # Step 1: Parse intent
      intent = IntentAnalyzer.new(claude, budget).call(
        message, session.conversation_history
      )
      Rails.logger.info "PromptChain Step1: commander=#{intent.commander.inspect} bracket=#{intent.bracket} styles=#{intent.play_styles.inspect}"

      # Step 2: Retrieve candidate cards (RAG)
      candidates = CardRetriever.new(budget).call(intent)
      Rails.logger.info "PromptChain Step2: #{candidates.size} candidates"

      # Step 3: Build deck (LLM selects from injected list)
      built = DeckBuilder.new(claude, budget).call(intent, candidates)
      Rails.logger.info "PromptChain Step3: #{built.card_names.size} cards, commander=#{built.commander&.name.inspect}"

      # Step 4: Validate
      validation = DeckValidator.new(budget).call(built, intent, candidates)

      # Step 5: Explain
      explanation = DeckExplainer.new(claude, budget).call(built, validation, intent)

      latency = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - start_time) * 1000).round

      MetricEvent.record(
        event_type: "chat_request",
        session_id: session.id,
        duration_ms: latency,
        tokens_input: budget.total_input,
        tokens_output: budget.total_output,
        cost_usd: budget.total_cost,
        metadata: { intent: intent.commander, bracket: intent.bracket }
      )

      ChainResult.new(
        intent: intent,
        candidate_cards: candidates,
        built_deck: built,
        validation: validation,
        explanation: explanation,
        token_summary: budget.summary
      )
    end
  end
end
