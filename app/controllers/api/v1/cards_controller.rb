module Api
  module V1
    class CardsController < ApplicationController
      def search
        cards = Card.all
        cards = cards.search_name(params[:q]) if params[:q].present?
        cards = cards.within_color_identity(colors_param) if colors_param.present?
        cards = cards.where(type_line: params[:type]) if params[:type].present?
        cards = cards.where("cmc <= ?", params[:cmc_max].to_f) if params[:cmc_max].present?
        cards = cards.legal_in_commander.limit(50)

        render json: CardBlueprint.render_as_json(cards, view: :minimal)
      end

      private

      def colors_param
        return nil if params[:colors].blank?
        params[:colors].split(",").map(&:strip).map(&:upcase)
      end
    end
  end
end
