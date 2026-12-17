class CreateAuthSessions < ActiveRecord::Migration[7.1]
  def change
    create_table :auth_sessions, id: :uuid do |t|
      t.references :user, type: :uuid, null: false, foreign_key: true
      t.string :user_agent
      t.inet :ip
      t.datetime :last_used_at
      t.datetime :revoked_at

      t.timestamps
    end
  end
end
