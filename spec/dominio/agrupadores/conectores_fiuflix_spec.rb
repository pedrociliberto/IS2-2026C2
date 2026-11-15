require_relative '../../../dominio/agrupadores/conectores_fiuflix'

describe 'ConectoresFiuflix' do
  it 'deberia instanciase los conectores de catalogo, telegram y clima' do
    conector_catalogo = double('ConectorCatalogo')
    conector_telegram = double('ConectorTelegram')
    conector_clima = double('ConectorClima')

    conectores = ConectoresFiuflix.new(conector_catalogo, conector_telegram, conector_clima)

    expect(conectores.catalogo).to eq(conector_catalogo)
    expect(conectores.telegram).to eq(conector_telegram)
    expect(conectores.clima).to eq(conector_clima)
  end
end
