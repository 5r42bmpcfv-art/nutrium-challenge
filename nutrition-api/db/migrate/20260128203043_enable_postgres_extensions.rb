class EnablePostgresExtensions < ActiveRecord::Migration[8.1]
  def change
    enable_extension 'pgcrypto' unless extension_enabled?('pgcrypto')
    enable_extension 'pg_trgm' unless extension_enabled?('pg_trgm')
    enable_extension 'cube' unless extension_enabled?('cube')
    enable_extension 'earthdistance' unless extension_enabled?('earthdistance')
  end
end
