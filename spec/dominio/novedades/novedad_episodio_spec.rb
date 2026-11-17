require 'date'
require_relative '../../../dominio/novedades/novedad_episodio'
require_relative '../../../dominio/contenido/contenido_episodico/serie'
require_relative '../../../dominio/contenido/contenido_episodico/episodio'

describe 'NovedadEpisodio' do
  it 'deberia exponer el titulo de su serie y los datos del episodio' do
    serie = Serie.new('SERIE001', 'Breaking Bad', 'Drama', 2008)
    episodio = Episodio.new('CAP001', 1, 'Pilot', 1, Date.new(2026, 11, 10))

    novedad = NovedadEpisodio.new(serie, episodio)

    expect(novedad).to have_attributes(titulo: 'Breaking Bad', nombre_episodio: 'Pilot',
                                       episodio: 1, temporada: 1,
                                       fecha_carga: Date.new(2026, 11, 10))
  end
end
