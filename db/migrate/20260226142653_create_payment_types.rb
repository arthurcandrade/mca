class CreatePaymentTypes < ActiveRecord::Migration[8.1]
  def change
    create_table :payment_types do |t|
      t.string :name
      t.boolean :active, default: true

      t.timestamps
    end
  end
end
