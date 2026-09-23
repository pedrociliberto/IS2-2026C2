Sequel.migration do
  up do
    alter_table(:job_applications) do
      drop_foreign_key :offer_id
      add_foreign_key :offer_id, :job_offers, on_delete: :cascade
    end
  end

  down do
    alter_table(:job_applications) do
      drop_foreign_key :offer_id
      add_foreign_key :offer_id, :job_offers
    end
  end
end
