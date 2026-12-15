Sequel.migration do
  up do
    create_table(:chats) do
      primary_key :id
      Bignum :chat_id, unique: true
      String :estado
      Date :created_on
      Date :updated_on
    end
  end

  down do
    drop_table(:chats)
  end
end
