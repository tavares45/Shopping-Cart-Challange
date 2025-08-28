FactoryBot.define do
  factory :cart_item do
    quantity { 1 }
    price { 10.0 }
    association :cart
    association :product

    trait :with_multiple_quantity do
      quantity { 3 }
    end

    trait :with_different_price do
      price { 15.99 }
    end
  end
end