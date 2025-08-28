FactoryBot.define do
  factory :cart do
    total_price { 0.0 }
    abandoned { false }
    last_interaction_at { Time.current }
    
    factory :shopping_cart, class: 'Cart' do
    end

    trait :abandoned do
      abandoned { true }
      last_interaction_at { 2.days.ago }
    end

    trait :active do
      abandoned { false }
      last_interaction_at { Time.current }
    end

    trait :with_items do
      transient do
        items_count { 3 }
      end

      after(:create) do |cart, evaluator|
        create_list(:cart_item, evaluator.items_count, cart: cart)
        cart.update(total_price: cart.cart_items.sum(:price))
      end
    end

    trait :with_user do
      association :user
    end
  end
end