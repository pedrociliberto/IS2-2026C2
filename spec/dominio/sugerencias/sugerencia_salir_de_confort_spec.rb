require_relative '../../../dominio/sugerencias/sugerencia_salir_de_confort'

describe 'SugerenciaSalirDeConfort' do
  let(:peli_drama1) { Pelicula.new('PELI001', 'El Padrino', 'Drama', 1972, Date.new(2020, 1, 1)) }
  let(:peli_drama2) { Pelicula.new('PELI002', 'Forrest Gump', 'Drama', 1994, Date.new(2020, 1, 1)) }
  let(:peli_drama3) { Pelicula.new('PELI003', 'Titanic', 'Drama', 1997, Date.new(2020, 1, 1)) }
  let(:peli_comedia) { Pelicula.new('PELI004', 'Toy Story', 'Comedia', 1995, Date.new(2020, 1, 1)) }
  let(:peli_comedia2) { Pelicula.new('PELI007', 'The Mask', 'Comedia', 1994, Date.new(2020, 1, 1)) }
  let(:peli_terror) { Pelicula.new('PELI005', 'Alien', 'Terror', 1979, Date.new(2020, 1, 1)) }
  let(:peli_accion) { Pelicula.new('PELI006', 'Die Hard', 'Acción', 1988, Date.new(2020, 1, 1)) }
  let(:catalogo) { [peli_drama1, peli_drama2, peli_drama3, peli_comedia] }
  let(:catalogo_extendido) { catalogo + [peli_terror, peli_accion, peli_comedia2] }
  let(:miniserie_comedia) { Miniserie.new('MINISERIE001', 'Chernobyl', 'Comedia', 2019) }

  it 'deberia inciarse con el contenido disponible y el visto' do
    sugerencia = SugerenciaSalirDeConfort.new(catalogo, [peli_drama1, peli_comedia])

    expect(sugerencia.instance_variable_get(:@contenidos)).to eq(catalogo)
    expect(sugerencia.instance_variable_get(:@contenidos_vistos)).to eq([peli_drama1, peli_comedia])
  end

  it 'deberia sugerir películas del género que nunca vio' do
    sugerencia = SugerenciaSalirDeConfort.new(catalogo, [peli_drama1, peli_drama2])
    expect(sugerencia.sugerir).to include(peli_comedia)
  end

  it 'deberia permitir sugerir llamando directamente al método de clase' do
    sugerencias = SugerenciaSalirDeConfort.sugerir(catalogo, [peli_drama1, peli_drama2])
    expect(sugerencias).to include(peli_comedia)
  end

  it 'debería sugerir a lo sumo 3 películas del género que nunca vio' do
    sugerencia = SugerenciaSalirDeConfort.new(catalogo_extendido, [peli_drama1, peli_drama2])
    sugerencias = sugerencia.sugerir

    expect(sugerencias.size).to be <= 3
  end

  it 'debería sugerir únicamente películas' do
    sugerencia = SugerenciaSalirDeConfort.new(catalogo + [miniserie_comedia],
                                              [peli_drama1, peli_drama2])
    sugerencias = sugerencia.sugerir

    expect(sugerencias).to all(be_a(Pelicula))
  end

  it 'deberia sugerir el genero menos visto si vio todos' do
    sugerencia = SugerenciaSalirDeConfort.new(catalogo + [peli_comedia2],
                                              [peli_drama1, peli_drama2, peli_drama3, peli_comedia])
    sugerencias = sugerencia.sugerir

    expect(sugerencias).to include(peli_comedia2)
  end

  it 'deberia dar una sugerencia vacia si no hay contenido para sugerir' do
    sugerencia = SugerenciaSalirDeConfort.new([peli_drama1], [peli_drama1])
    sugerencias = sugerencia.sugerir

    expect(sugerencias).to be_empty
  end

  it 'deberia contar series y miniseries vistas al calcular el género menos visto' do
    serie_comedia = Serie.new('SERIE001', 'Friends', 'Comedia', 1994)
    sugerencia = SugerenciaSalirDeConfort.new([peli_drama1, peli_drama2, peli_comedia,
                                               serie_comedia, miniserie_comedia],
                                              [peli_drama1, serie_comedia, miniserie_comedia])

    expect(sugerencia.sugerir).to eq([peli_drama2])
  end

  it 'no deberia considerar como nunca visto un género visto en una serie o miniserie' do
    serie_terror = Serie.new('SERIE001', 'The Walking Dead', 'Terror', 2010)
    miniserie_accion = Miniserie.new('MINI001', 'Band of Brothers', 'Acción', 2001)
    sugerencia = SugerenciaSalirDeConfort.new(
      [peli_drama1, peli_comedia, peli_terror, peli_accion, serie_terror, miniserie_accion],
      [peli_drama1, serie_terror, miniserie_accion]
    )

    expect(sugerencia.sugerir).to eq([peli_comedia])
  end
end
