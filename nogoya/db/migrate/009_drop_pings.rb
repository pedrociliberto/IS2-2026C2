Sequel.migration do
  up do
    drop_table(:pings)
  end
end
