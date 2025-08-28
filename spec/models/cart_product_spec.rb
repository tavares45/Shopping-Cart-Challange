require 'rails_helper'

RSpec.describe CartProduct, type: :model do
  let(:cart) { Cart.create!(total_price: 0) }
  let(:product) { Product.create!(name: "Test", price: 10.0) }
  let(:cart_product) { CartProduct.new(cart: cart, product: product, quantity: 2) }

  describe "validations" do
    it "is valid with valid attributes" do
      expect(cart_product).to be_valid
    end

    it "validates quantity greater than 0" do
      cart_product.quantity = 0
      expect(cart_product).not_to be_valid
    end

    it "validates presence of product" do
      cart_product.product = nil
      expect(cart_product).not_to be_valid
    end

    it "validates presence of cart" do
      cart_product.cart = nil
      expect(cart_product).not_to be_valid
    end
  end

  describe "callbacks" do
    it "sets prices before validation" do
      cart_product.valid?
      expect(cart_product.unit_price).to eq(10.0)
      expect(cart_product.total_price).to eq(20.0)
    end
  end
end