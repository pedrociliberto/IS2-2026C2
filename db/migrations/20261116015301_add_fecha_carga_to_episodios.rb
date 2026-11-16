Sequel.migration do
  up do
    add_column :episodios, :fecha_carga, Date
  end

  down do
    drop_column :episodios, :fecha_carga
  end
end
