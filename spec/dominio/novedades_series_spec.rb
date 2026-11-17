require 'date'
require_relative '../../dominio/novedades_series'
require_relative '../../dominio/contenido/contenido_episodico/serie'
require_relative '../../dominio/contenido/contenido_episodico/episodio'

describe 'NovedadesSeries' do
  it 'deberia obtener el episodio cargado mas recientemente de una serie' do
    serie = Serie.new('SERIE001', 'Breaking Bad', 'Drama', 2008)
    serie.agregar_episodio(Episodio.new('CAP001', 1, 'Pilot', 1, Date.new(2026, 11, 8)))
    serie.agregar_episodio(Episodio.new('CAP002', 2, 'Cat in the Bag', 1, Date.new(2026, 11, 10)))

    novedad = NovedadesSeries.new([serie]).obtener

    expect(novedad).to have_attributes(titulo: 'Breaking Bad', nombre_episodio: 'Cat in the Bag')
  end
end
