module Ai
  module PromptContext
    PROMPTS_DIR = Rails.root.join("config", "prompts")

    def self.load(filename)
      @cache ||= {}
      @cache[filename] ||= File.read(PROMPTS_DIR.join(filename))
    end

    def self.commander_rules    = load("commander_rules.md")
    def self.hallucination_guard = load("hallucination_guard.md")
    def self.query_optimization  = load("query_optimization.md")
  end
end
