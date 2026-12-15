Sequel.migration do
  up do
    alter_table(:job_offers) do
      add_column :experience, Integer
    end
  end

  down do
    alter_table(:job_offers) do
      drop_column :experience
    end
  end
end
