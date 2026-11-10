Sequel.migration do
  up do
    create_table(:episodios) do
      primary_key :id
      foreign_key :contenido_id, :contenidos, null: false, on_delete: :cascade
      String :identificador
      Integer :numero
      String :nombre
      Integer :temporada
      Date :created_on
      Date :updated_on
    end
  end

  down do
    drop_table(:episodios)
  end
end
