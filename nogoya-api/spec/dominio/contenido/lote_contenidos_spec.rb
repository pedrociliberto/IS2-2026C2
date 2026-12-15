require_relative '../../../dominio/contenido/lote_contenidos'
require_relative '../../../dominio/contenido/datos_contenido'

describe 'LoteContenidos' do
  it 'deberia recorrer los datos agregados en el orden en que se agregaron' do
    lote = LoteContenidos.new(2)
    inception = DatosContenido.new('PELI001', 'Inception', 'Ciencia ficción', 2010)
    interstellar = DatosContenido.new('PELI002', 'Interstellar', 'Ciencia ficción', 2014)

    lote.agregar(inception)
    lote.agregar(interstellar)

    expect(lote.each.to_a).to eq([inception, interstellar])
  end
end
