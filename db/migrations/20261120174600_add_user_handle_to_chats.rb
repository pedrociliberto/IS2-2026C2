Sequel.migration do
  up do
    add_column :chats, :user_handle, String
  end

  down do
    drop_column :chats, :user_handle
  end
end
