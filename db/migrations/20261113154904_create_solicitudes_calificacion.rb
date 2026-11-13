Sequel.migration do
  up do
    create_table(:solicitudes_calificacion) do
      primary_key :id
      foreign_key :usuario_id, :usuarios, null: false, on_delete: :cascade
      String :id_contenido, null: false
      Date :created_on
      Date :updated_on
    end
  end

  down do
    drop_table(:solicitudes_calificacion)
  end
end
