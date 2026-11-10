require_relative './abstract_repository'

class RepositorioContenidos < AbstractRepository
  self.table_name = :contenidos
  self.model_class = 'Pelicula'

  def buscar_por_identificador(identificador)
    fila = dataset.where(identificador:).first
    return nil if fila.nil?

    load_object(fila)
  end

  protected

  def load_object(fila)
    clase = clase_segun_tipo(fila[:tipo])
    contenido = clase.new(fila[:identificador], fila[:titulo], fila[:genero], fila[:anio])
    contenido.id = fila[:id]
    contenido
  end

  def clase_segun_tipo(tipo)
    { Pelicula::TIPO => Pelicula, Serie::TIPO => Serie }.fetch(tipo)
  end

  def changeset(contenido)
    {
      identificador: contenido.identificador,
      tipo: contenido.tipo,
      titulo: contenido.titulo,
      genero: contenido.genero,
      anio: contenido.anio
    }
  end
end
