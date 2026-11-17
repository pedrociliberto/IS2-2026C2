require 'date'
require_relative '../../dominio/novedades_miniseries'
require_relative '../../dominio/contenido/contenido_episodico/miniserie'
require_relative '../../dominio/contenido/contenido_episodico/episodio'

describe 'NovedadesMiniseries' do
  it 'deberia obtener el episodio cargado mas recientemente de una miniserie' do
    miniserie = Miniserie.new('MINI001', "The Queen's Gambit", 'Drama', 2020)
    miniserie.agregar_episodio(Episodio.new('CAP101', 1, 'Openings', nil, Date.new(2026, 11, 8)))
    miniserie.agregar_episodio(Episodio.new('CAP102', 2, 'Exchanges', nil, Date.new(2026, 11, 10)))

    novedad = NovedadesMiniseries.new([miniserie]).obtener

    expect(novedad).to have_attributes(titulo: "The Queen's Gambit", nombre_episodio: 'Exchanges')
  end

  it 'deberia obtener el episodio cargado mas recientemente entre varias miniseries' do
    queens_gambit = Miniserie.new('MINI001', "The Queen's Gambit", 'Drama', 2020)
    queens_gambit.agregar_episodio(Episodio.new('CAP101', 1, 'Openings', nil,
                                                Date.new(2026, 11, 8)))

    chernobyl = Miniserie.new('MINI002', 'Chernobyl', 'Drama', 2019)
    chernobyl.agregar_episodio(Episodio.new('CAP201', 1, '1:23:45', nil, Date.new(2026, 11, 10)))

    novedad = NovedadesMiniseries.new([queens_gambit, chernobyl]).obtener

    expect(novedad).to have_attributes(titulo: 'Chernobyl', nombre_episodio: '1:23:45')
  end
end
