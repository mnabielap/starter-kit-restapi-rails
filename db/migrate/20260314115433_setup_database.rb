# frozen_string_literal: true

class SetupDatabase < ActiveRecord::Migration[7.1]
  def change
    # 1. Enable UUIDs
    enable_extension 'pgcrypto' unless extension_enabled?('pgcrypto')

    # 2. Create Users Table
    create_table :users, id: :uuid do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.string :password_digest, null: false
      t.string :role, default: 'user', null: false
      t.boolean :is_email_verified, default: false, null: false

      t.timestamps
    end
    add_index :users, :email, unique: true

    # 3. Create Tokens Table
    create_table :tokens do |t|
      t.string :token, null: false
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.string :token_type, null: false
      t.datetime :expires, null: false
      t.boolean :blacklisted, default: false, null: false

      t.timestamps
    end
    add_index :tokens, :token, unique: true
    add_index :tokens,[:token, :token_type]
  end
end