Sequel.migration do
  up do
    create_table(:mis_listas) do
      primary_key :id
      foreign_key :usuario_id, :usuarios, null: false, unique: true, on_delete: :cascade
      Date :created_on
      Date :updated_on
    end

    create_table(:items_mi_lista) do
      primary_key :id
      foreign_key :mi_lista_id, :mis_listas, null: false, on_delete: :cascade
      String :id_contenido, null: false
      Date :created_on
      Date :updated_on
    end
  end

  down do
    drop_table(:items_mi_lista)
    drop_table(:mis_listas)
  end
end
