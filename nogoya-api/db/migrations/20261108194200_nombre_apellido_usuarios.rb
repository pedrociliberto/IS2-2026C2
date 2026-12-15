Sequel.migration do
  up do
    add_column :usuarios, :nombre, String
    add_column :usuarios, :apellido, String
  end

  down do
    drop_column :usuarios, :nombre
    drop_column :usuarios, :apellido
  end
end
