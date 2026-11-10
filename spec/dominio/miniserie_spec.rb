require_relative '../../dominio/miniserie'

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
end
