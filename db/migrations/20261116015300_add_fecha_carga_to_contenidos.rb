Sequel.migration do
  up do
    add_column :contenidos, :fecha_carga, Date
  end

  down do
    drop_column :contenidos, :fecha_carga
  end
end
