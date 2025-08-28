class Cart < ApplicationRecord
  has_many :cart_products, dependent: :destroy

  scope :active, -> { where(abandoned: false) }
  scope :abandoned, -> { where(abandoned: true) }

  validates_numericality_of :total_price, greater_than_or_equal_to: 0

  ABANDONED_THRESHOLD = 3.hours
  REMOVAL_THRESHOLD = 7.hours

  def abandoned?
    abandoned
  end

  def mark_as_abandoned!
    update!(abandoned: true)
  end

  def abandoned_for_too_long?
    return false if last_interaction_at.nil?
    abandoned? && last_interaction_at < REMOVAL_THRESHOLD.ago
  end

  def inactive_for_abandonment?
    return false if last_interaction_at.nil?
    !abandoned? && last_interaction_at < ABANDONED_THRESHOLD.ago
  end

  def remove_if_abandoned!
    destroy! if abandoned_for_too_long?
  end

  def add_product(product, quantity)
    item = cart_products.find_or_initialize_by(product: product)
    item.quantity = item.persisted? ? item.quantity + quantity.to_i : quantity.to_i
    item.save!
    update_column(:last_interaction_at, Time.current)
    item
  end
end
