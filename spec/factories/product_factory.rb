FactoryBot.define do
  factory :product do
    sequence(:name) { |n| "Product #{n}" }
    price { 9.99 }
    description { "A sample product description" }
    stock_quantity { 100 }

    trait :out_of_stock do
      stock_quantity { 0 }
    end

    trait :expensive do
      price { 99.99 }
    end

    trait :cheap do
      price { 1.99 }
    end
  end
end