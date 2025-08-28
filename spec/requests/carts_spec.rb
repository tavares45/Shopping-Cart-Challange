require 'rails_helper'

RSpec.describe "/carts", type: :request do
  let(:product) { Product.create!(name: "Test Product", price: 10.0) }
  let(:cart) { Cart.create!(total_price: 0) }
  let!(:cart_product) { CartProduct.create!(cart: cart, product: product, quantity: 1) }

  describe "POST /cart/add_item" do
    context 'when the product already is in the cart' do
      it 'updates the quantity of the existing item' do
        expect {
          post '/cart/add_item', params: { product_id: product.id, quantity: 2 }, as: :json
        }.to change { cart_product.reload.quantity }.from(1).to(3)
      end

      it 'returns http success' do
        post '/cart/add_item', params: { product_id: product.id, quantity: 1 }, as: :json
        expect(response).to have_http_status(:ok)
      end
    end

    context 'when the product is not in the cart' do
      let(:new_product) { Product.create!(name: "New Product", price: 15.0) }

      it 'adds new product to cart' do
        expect {
          post '/cart/add_item', params: { product_id: new_product.id, quantity: 2 }, as: :json
        }.to change(CartProduct, :count).by(1)
      end
    end
  end

  describe "GET /cart" do
    it "returns cart contents" do
      get '/cart', as: :json
      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)).to have_key('products')
    end
  end

  describe "DELETE /cart/:product_id" do
    it "removes product from cart" do
      expect {
        delete "/cart/#{product.id}", as: :json
      }.to change(CartProduct, :count).by(-1)
    end
  end
end