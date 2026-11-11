Sequel.migration do
  up do
    create_table(:visualizaciones) do
      primary_key :id
      foreign_key :usuario_id, :usuarios, null: false, on_delete: :cascade
      String :id_contenido, null: false
      Date :created_on
      Date :updated_on
    end
  end

  down do
    drop_table(:visualizaciones)
  end
end
