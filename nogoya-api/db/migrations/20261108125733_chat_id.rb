Sequel.migration do
  up do
    add_column :usuarios, :chat_id, :Bignum
  end

  down do
    drop_column :usuarios, :chat_id
  end
end
