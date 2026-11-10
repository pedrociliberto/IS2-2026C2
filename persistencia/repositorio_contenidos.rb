require_relative './abstract_repository'

class RepositorioContenidos < AbstractRepository
  self.table_name = :contenidos
  self.model_class = 'Pelicula'

  TIPOS = { Pelicula => 'pelicula' }.freeze

  def buscar_por_identificador(identificador)
    fila = dataset.where(identificador:).first
    return nil if fila.nil?

    load_object(fila)
  end

  protected

  def load_object(fila)
    pelicula = Pelicula.new(fila[:identificador], fila[:titulo], fila[:genero], fila[:anio])
    pelicula.id = fila[:id]
    pelicula
  end

  def changeset(contenido)
    {
      identificador: contenido.identificador,
      tipo: TIPOS.fetch(contenido.class),
      titulo: contenido.titulo,
      genero: contenido.genero,
      anio: contenido.anio
    }
  end
end
