class CreateVehicles < ActiveRecord::Migration[8.1]
  def change
    create_table :vehicles do |t|
      t.string :marca
      t.string :modelo
      t.integer :ano
      t.string :cor
      t.string :placa
      t.decimal :kilometragem

      t.timestamps
    end
  end
end
