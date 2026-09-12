Sequel.migration do
  up do
    create_table(:job_applications) do
      primary_key :id
      foreign_key :offer_id, :job_offers
      String :first_name
      String :last_name
      String :email
      Date :birthdate
    end
  end

  down do
    drop_table(:job_application)
  end
end
