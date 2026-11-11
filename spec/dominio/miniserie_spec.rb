require_relative '../../dominio/contenido/contenido_episodico/miniserie'
require_relative '../../dominio/contenido/contenido_episodico/episodio'

describe 'Miniserie' do
  it 'deberia crearse con su identificador, título, género y año' do
    miniserie = Miniserie.new('MINI001', 'Gambito de Dama', 'Drama', 2020)

    expect(miniserie).to have_attributes(identificador: 'MINI001', titulo: 'Gambito de Dama',
                                         genero: 'Drama', anio: 2020)
  end

  it 'deberia ser de tipo miniserie' do
    miniserie = Miniserie.new('MINI001', 'Gambito de Dama', 'Drama', 2020)

    expect(miniserie.tipo).to eq('miniserie')
  end

  it 'deberia agregar un episodio' do
    miniserie = Miniserie.new('MINI001', 'Gambito de Dama', 'Drama', 2020)
    episodio = Episodio.new('MEP004', 4, 'Medio juego')

    miniserie.agregar_episodio(episodio)

    expect(miniserie.episodios).to eq([episodio])
  end

  it 'deberia rechazar crear una miniserie con identificador inválido' do
    expect do
      Miniserie.new('MINI-001', 'Gambito de Dama', 'Drama', 2020)
    end.to raise_error(IdentificadorInvalidoError)
  end

  it 'deberia rechazar crear una miniserie con datos obligatorios faltantes' do
    expect do
      Miniserie.new('MINI002', '', 'Drama', 2020)
    end.to raise_error(DatosObligatoriosFaltantesError)
  end

  it 'deberia rechazar crear una miniserie con año que no es un número' do
    expect do
      Miniserie.new('MINI003', 'Gambito de Dama', 'Drama', 'dos mil veinte')
    end.to raise_error(AnioInvalidoError)
  end

  it 'no deberia ser individualmente visualizable' do
    miniserie = Miniserie.new('MINI001', 'Gambito de Dama', 'Drama', 2020)

    expect(miniserie.es_individualmente_visualizable?).to be false
  end
end
