require_relative '../../../dominio/sugerencias/sugerencia_distender'

describe 'SugerenciaDistender' do
  let(:peli_drama1) { Pelicula.new('PELI001', 'El Padrino', 'Drama', 1972) }
  let(:peli_drama2) { Pelicula.new('PELI002', 'Forrest Gump', 'Drama', 1994) }
  let(:peli_drama3) { Pelicula.new('PELI003', 'Titanic', 'Drama', 1997) }
  let(:peli_comedia) { Pelicula.new('PELI004', 'Toy Story', 'Comedia', 1995) }

  let(:catalogo) { [peli_drama1, peli_drama2, peli_drama3, peli_comedia] }

  it 'deberia sugerir solo dramas si está lloviendo' do
    sugerencias = SugerenciaDistender.sugerir(catalogo, [], true)
    expect(sugerencias).to contain_exactly(peli_drama1, peli_drama2, peli_drama3)
  end

  it 'no deberia sugerir nada si está lloviendo y no hay dramas' do
    catalogo_sin_dramas = [peli_comedia]
    sugerencias = SugerenciaDistender.sugerir(catalogo_sin_dramas, [], true)
    expect(sugerencias).to be_empty
  end
end
