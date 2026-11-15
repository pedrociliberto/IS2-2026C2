require_relative '../../../dominio/agrupadores/conectores_fiuflix'

describe 'ConectoresFiuflix' do
  it 'deberia instanciase los conectores de catalogo y telegram' do
    conector_catalogo = double('ConectorCatalogo')
    conector_telegram = double('ConectorTelegram')

    conectores = ConectoresFiuflix.new(conector_catalogo, conector_telegram)

    expect(conectores.catalogo).to eq(conector_catalogo)
    expect(conectores.telegram).to eq(conector_telegram)
  end
end
