require_relative '../../../dominio/agrupadores/conectores_fiuflix'

describe 'ConectoresFiuflix' do
  it 'deberia instanciase los conectores de catalogo, telegram, clima y el proveedor de fecha' do
    conector_catalogo = double('ConectorCatalogo')
    conector_telegram = double('ConectorTelegram')
    conector_clima = double('ConectorClima')
    proveedor_fecha = double('ProveedorFecha')

    conectores = ConectoresFiuflix.new(conector_catalogo, conector_telegram, conector_clima,
                                       proveedor_fecha)

    expect(conectores.catalogo).to eq(conector_catalogo)
    expect(conectores.telegram).to eq(conector_telegram)
    expect(conectores.clima).to eq(conector_clima)
    expect(conectores.fecha).to eq(proveedor_fecha)
  end
end
