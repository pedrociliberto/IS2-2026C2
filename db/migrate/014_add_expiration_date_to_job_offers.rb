Sequel.migration do
  up do
    alter_table(:job_offers) do
      add_column :expiration_date, Date
    end
  end

  down do
    alter_table(:job_offers) do
      drop_column :expiration_date
    end
  end
end
