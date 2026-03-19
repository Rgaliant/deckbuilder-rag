module Ai
  class TokenBudgetManager
    TOTAL_BUDGET = ENV.fetch("TOKEN_BUDGET_PER_CHAIN", 30_000).to_i

    # Rough cost per token (claude-sonnet-4-6 pricing approx)
    INPUT_COST_PER_TOKEN = 0.000_003  # $3 per 1M
    OUTPUT_COST_PER_TOKEN = 0.000_015 # $15 per 1M

    STEP_BUDGETS = {
      intent_analyzer:  { max_tokens: 1_024 },
      card_retriever:   { max_tokens: 0 },     # no LLM call
      deck_builder:     { max_tokens: 8_192 },
      deck_validator:   { max_tokens: 2_048 },
      deck_explainer:   { max_tokens: 4_096 }
    }.freeze

    attr_reader :total_input, :total_output

    def initialize
      @total_input = 0
      @total_output = 0
    end

    def budget_for(step)
      STEP_BUDGETS.fetch(step, { max_tokens: 2_048 })
    end

    def remaining_budget
      TOTAL_BUDGET - (@total_input + @total_output)
    end

    def track!(response)
      usage = response["usage"] || {}
      @total_input  += usage["input_tokens"].to_i
      @total_output += usage["output_tokens"].to_i
    end

    def total_cost
      (@total_input * INPUT_COST_PER_TOKEN) + (@total_output * OUTPUT_COST_PER_TOKEN)
    end

    def over_budget?
      remaining_budget <= 0
    end

    def summary
      {
        total_input: @total_input,
        total_output: @total_output,
        cost_usd: total_cost.round(6),
        remaining: remaining_budget
      }
    end
  end
end
