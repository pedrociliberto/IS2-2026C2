class JobOfferRepository < BaseRepository
  self.table_name = :job_offers
  self.model_class = 'JobOffer'

  def all_active
    load_collection dataset.where(is_active: true)
  end

  def find_by_owner(user)
    load_collection dataset.where(user_id: user.id)
  end

  def search_active_not_expired_by_title(title, current_date)
    load_collection(dataset.where(is_active: true)
                           .where { expiration_date >= current_date }
                           .where(Sequel.like(:title, "%#{title}%")))
  end

  def deactivate_old_offers
    all_active.each do |offer|
      if offer.old_offer?
        offer.deactivate
        update(offer)
      end
    end
  end

  def all_active_not_expired(current_date)
    load_collection(dataset.where(is_active: true).where { expiration_date >= current_date })
  end

  def search_by_title(title)
    load_collection dataset.where(Sequel.like(:title, "%#{title}%"))
  end

  protected

  def load_object(a_record)
    user = UserRepository.new.find(a_record[:user_id])
    job_offer = build_job_offer(a_record, user)
    assign_metadata(job_offer, a_record)
    job_offer
  end

  def build_job_offer(a_record, user)
    details = JobOfferDetails.new(
      user,
      a_record[:title],
      a_record[:location],
      a_record[:description],
      a_record[:experience]
    )
    JobOffer.new(details, a_record[:expiration_date], a_record[:expiration_date] - 1, a_record[:is_active],
                 a_record[:id])
  end

  def assign_metadata(job_offer, a_record)
    job_offer.updated_on = a_record[:updated_on]
    job_offer.created_on = a_record[:created_on]
  end

  def changeset(offer)
    {
      title: offer.title,
      location: offer.location,
      experience: offer.required_experience,
      expiration_date: offer.expiration_date,
      description: offer.description,
      is_active: offer.is_active,
      user_id: offer.owner&.id
    }
  end
end
