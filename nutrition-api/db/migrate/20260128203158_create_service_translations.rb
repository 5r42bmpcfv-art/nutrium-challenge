class CreateServiceTranslations < ActiveRecord::Migration[8.1]
  def change
    create_table :service_translations, id: :uuid do |t|
      t.references :service, null: false, foreign_key: true, type: :uuid
      t.string :locale, null: false
      t.string :name, null: false
      t.text :description
      t.timestamps
    end

    add_index :service_translations, [:service_id, :locale], unique: true
    add_index :service_translations, :name, using: :gin, opclass: :gin_trgm_ops

    execute <<-SQL
      ALTER TABLE service_translations
      ADD COLUMN description_search tsvector
      GENERATED ALWAYS AS (to_tsvector('simple', coalesce(description, ''))) STORED;
    SQL

    add_index :service_translations, :description_search, using: :gin
  end
end