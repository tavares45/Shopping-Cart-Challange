require 'rails_helper'

RSpec.describe MarkCartAsAbandonedJob do
  describe '#perform' do
    it 'marks abandoned carts but does not remove them immediately' do
      active_cart = create(:cart, last_interaction_at: 1.minute.ago)
      recently_abandoned_cart = create(:cart, last_interaction_at: 5.minutes.ago)  

      described_class.new.perform

      expect(Cart.exists?(active_cart.id)).to be_truthy
      expect(Cart.exists?(recently_abandoned_cart.id)).to be_truthy
      
      expect(active_cart.reload.abandoned).to be_falsey
      expect(recently_abandoned_cart.reload.abandoned).to be_truthy
    end

    it 'removes only very old abandoned carts' do
      very_old_abandoned_cart = create(:cart, abandoned: true, last_interaction_at: 10.minutes.ago)
      recently_abandoned_cart = create(:cart, abandoned: true, last_interaction_at: 5.minutes.ago)

      described_class.new.perform

      expect(Cart.exists?(very_old_abandoned_cart.id)).to be_falsey
      expect(Cart.exists?(recently_abandoned_cart.id)).to be_truthy
      expect(recently_abandoned_cart.reload.abandoned).to be_truthy
    end

    it 'does not mark active carts' do
      active_cart = create(:cart, last_interaction_at: 2.minutes.ago)

      described_class.new.perform

      expect(Cart.exists?(active_cart.id)).to be_truthy
      expect(active_cart.reload.abandoned).to be_falsey
    end
  end
end