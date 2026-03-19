module Embedding
  class SentenceTransformer
    MODEL_NAME = "sentence-transformers/all-MiniLM-L6-v2"

    def self.instance
      @instance ||= new
    end

    def initialize
      @model = Informers.pipeline("feature-extraction", MODEL_NAME)
    end

    # Returns a flat array of 384 floats
    def encode(text)
      result = @model.call(text, pooling: "mean", normalize: true)
      result.flatten
    end

    # Batch encode multiple texts
    def encode_batch(texts)
      texts.map { |t| encode(t) }
    end
  end
end
