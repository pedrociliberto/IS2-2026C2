Sequel.migration do
  up do
    add_column :contenidos, :id_externo, String
    add_column :contenidos, :resumen, String, text: true
  end

  down do
    drop_column :contenidos, :id_externo
    drop_column :contenidos, :resumen
  end
end
