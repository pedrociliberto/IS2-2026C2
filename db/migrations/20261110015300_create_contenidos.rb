Sequel.migration do
  up do
    create_table(:contenidos) do
      primary_key :id
      String :identificador, unique: true
      String :tipo, null: false
      String :titulo
      String :genero
      Integer :anio
      Date :created_on
      Date :updated_on
    end
  end

  down do
    drop_table(:contenidos)
  end
end
