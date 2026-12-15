Sequel.migration do
  up do
    add_column :episodios, :titulo_completo, String
  end

  down do
    drop_column :episodios, :titulo_completo
  end
end
