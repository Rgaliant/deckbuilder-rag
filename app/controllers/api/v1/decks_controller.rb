module Api
  module V1
    class DecksController < ApplicationController
      def show
        deck = Deck.includes(deck_cards: :card).find(params[:id])
        render json: DeckBlueprint.render_as_hash(deck, view: :with_cards)
      end

      def update
        deck = Deck.find(params[:id])
        deck.update!(deck_update_params)
        render json: DeckBlueprint.render_as_hash(deck)
      end

      private

      def deck_update_params
        params.permit(:name, :strategy_notes, :mulligan_guide, :bracket, :status)
      end
    end
  end
end
