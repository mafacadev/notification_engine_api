class CreateNotificationRequests < ActiveRecord::Migration[7.2]
  def change
    create_table :notification_requests do |t|
      t.string :status
      t.string :kind
      t.string :recipient
      t.jsonb :payload

      t.timestamps
    end
  end
end
