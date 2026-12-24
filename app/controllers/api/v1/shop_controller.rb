# API controller for shop operations.
class Api::V1::ShopController < ApplicationController
  before_action :authenticate_user!

  # GET /api/v1/shop/items
  # Lists all active shop items.
  def items
    @items = ShopItem.where(status: [ "active", "in stock", "stock", nil, "" ]).order(:cost)
    render json: { items: @items.map { |i| item_response(i) } }
  end

  private

  def item_response(item)
    {
      id: item.id,
      name: item.name,
      description: item.description,
      cost: item.cost,
      image_url: item.image_url
    }
  end
end
