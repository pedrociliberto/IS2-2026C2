require_relative '../../dominio/contenido/contenido_episodico/serie'
require_relative '../../dominio/contenido/contenido_episodico/episodio'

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

  it 'deberia agregar un episodio' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    episodio = Episodio.new('EP003', 3, 'Red Tide', 1)

    serie.agregar_episodio(episodio)

    expect(serie.episodios).to eq([episodio])
  end

  it 'deberia conocer sus temporadas ordenadas y sin repetir' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    serie.agregar_episodio(Episodio.new('EP301', 1, 'Uno', 3))
    serie.agregar_episodio(Episodio.new('EP302', 2, 'Dos', 3))
    serie.agregar_episodio(Episodio.new('EP101', 1, 'Pilot', 1))

    expect(serie.temporadas).to eq([1, 3])
  end

  it 'deberia rechazar un episodio con identificador ya registrado' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    serie.agregar_episodio(Episodio.new('EP001', 1, 'Pilot', 1))

    expect { serie.agregar_episodio(Episodio.new('EP001', 2, 'Otro', 1)) }
      .to raise_error(EpisodioYaRegistradoError)
  end

  it 'deberia rechazar un episodio con mismo número y temporada que otro' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    serie.agregar_episodio(Episodio.new('EP001', 1, 'Pilot', 1))

    expect { serie.agregar_episodio(Episodio.new('EP999', 1, 'Otro', 1)) }
      .to raise_error(EpisodioRepetidoError)
  end
end
