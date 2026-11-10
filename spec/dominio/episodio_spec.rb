require_relative '../../dominio/contenido/contenido_episodico/episodio'

describe 'Episodio' do
  it 'deberia crearse con su identificador, número, nombre y temporada' do
    episodio = Episodio.new('EP003', 3, 'Red Tide', 1)

    expect(episodio).to have_attributes(identificador: 'EP003', numero: 3,
                                        nombre: 'Red Tide', temporada: 1)
  end

  it 'deberia poder crearse sin temporada para una miniserie' do
    episodio = Episodio.new('MEP004', 4, 'Medio juego')

    expect(episodio.temporada).to be_nil
  end
end
