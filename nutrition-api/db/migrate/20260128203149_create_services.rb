class CreateServices < ActiveRecord::Migration[8.1]
  def change
    create_table :services, id: :uuid do |t|
      t.string :name, null: false
      t.text :description

      t.timestamps
    end

    add_index :services, :name, using: :gin, opclass: :gin_trgm_ops
    
    execute <<-SQL
      ALTER TABLE services
      ADD COLUMN description_search tsvector
      GENERATED ALWAYS AS (to_tsvector('english', coalesce(description, ''))) STORED;
    SQL

    add_index :services, :description_search, using: :gin
  end
end