require_relative './abstract_repository'

class RepositorioEpisodios < AbstractRepository
  self.table_name = :episodios
  self.model_class = 'Episodio'

  def guardar(episodio, contenido)
    fila = changeset(episodio).merge(contenido_id: contenido.id, created_on: Date.today)
    episodio.id = dataset.insert(fila)
    episodio
  end

  def episodios_de(contenido)
    load_collection(dataset.where(contenido_id: contenido.id).order(:temporada, :numero).all)
  end

  def existe?(identificador)
    !dataset.where(identificador:).empty?
  end

  def buscar_por_identificador(identificador)
    fila = dataset.where(identificador:).first
    return nil if fila.nil?

    load_object(fila)
  end

  protected

  def load_object(fila)
    episodio = Episodio.new(fila[:identificador], fila[:numero], fila[:nombre], fila[:temporada],
                            fila[:fecha_carga])
    episodio.id = fila[:id]
    episodio.titulo_completo = fila[:titulo_completo]
    episodio
  end

  def changeset(episodio)
    {
      identificador: episodio.identificador,
      numero: episodio.numero,
      nombre: episodio.nombre,
      temporada: episodio.temporada,
      titulo_completo: episodio.titulo_completo,
      fecha_carga: episodio.fecha_carga
    }
  end
end
