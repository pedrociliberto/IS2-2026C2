require_relative '../../dominio/serie'

describe 'Serie' do
  it 'deberia crearse con su identificador, título, género y año' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)

    expect(serie).to have_attributes(identificador: 'SER001', titulo: 'El Mentalista',
                                     genero: 'Policial', anio: 2008)
  end

  it 'deberia ser de tipo serie' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)

    expect(serie.tipo).to eq('serie')
  end
end
