class CartsController < ApplicationController
  before_action :set_cart, only: %i[show add_item remove_item]
  before_action :set_cart_product, only: %i[remove_item]
  before_action :validate_cart_params, only: %i[create add_item]

  def create
    product = find_product
    return unless product

    quantity = params[:quantity].to_i
    if quantity <= 0
      return render json: { error: I18n.t('cart_product.quantity.greater_than') }, status: :unprocessable_entity
    end

    find_or_create_cart
    cart_product = @cart.add_product(product, quantity)

    if cart_product.persisted?
      render json: cart_payload(@cart), status: :ok
    else
      render json: { errors: cart_product.errors }, status: :unprocessable_entity
    end
  end

  def show
    render json: cart_payload(@cart), status: :ok
  end

  def add_item
    product = find_product
    return unless product

    item = @cart.add_product(product, cart_params[:quantity])
    
    if item.persisted?
      render json: cart_payload(@cart), status: :ok
    else
      render json: { errors: item.errors.messages }, status: :unprocessable_entity
    end
  end

  def remove_item
    if @cart_product
      @cart_product.destroy
      render json: cart_payload(@cart), status: :ok
    else
      product_not_found
    end
  end

  private

  def find_or_create_cart
    @cart = if session[:cart_id] && Cart.exists?(session[:cart_id])
              Cart.find(session[:cart_id])
            else
              cart = Cart.joins(:cart_products)
                        .find_by(cart_products: { product_id: params[:product_id] || params[:id] }) || Cart.create!(total_price: 0)
              session[:cart_id] = cart.id
              cart
            end
  end

  def find_product
    Product.find(params[:product_id])
  rescue ActiveRecord::RecordNotFound
    product_not_found
    nil
  end

  def cart_payload(cart)
    {
      id: cart.id,
      products: cart.cart_products.includes(:product).map do |item|
        {
          id: item.product_id,
          name: item.product.name,
          quantity: item.quantity,
          unit_price: item.unit_price.to_f,
          total_price: item.total_price.to_f
        }
      end,
      total_price: cart.total_price.to_f
    }
  end

  def set_cart
    @cart = find_or_create_cart
  end

  def validate_cart_params
    params.require(:product_id)
    params.require(:quantity)
  rescue ActionController::ParameterMissing => e
    message = case e.param
              when :product_id then I18n.t('errors.messages.missing_product_id')
              when :quantity then I18n.t('errors.messages.missing_quantity')
              else e.message
              end
    
    render json: { errors: [message] }, status: :unprocessable_entity and return
  end

  def cart_params
    params.permit(:product_id, :quantity)
  end

  def set_cart_product
    id = params[:product_id] || params[:id]
    @cart_product = @cart.cart_products.find_by(product_id: id)
  end

  def product_not_found
    render json: { errors: I18n.t('errors.messages.product_not_found') }, status: :not_found
  end
end