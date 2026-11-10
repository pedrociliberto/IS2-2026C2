require 'webmock/rspec'
require_relative '../../conectores/conector_catalogo'

describe 'ConectorCatalogo' do
  let(:conector) { ConectorCatalogo.new('clave') }

  it 'deberia obtener el resumen de un contenido por su identificador externo' do
    stub_request(:get, ConectorCatalogo::URL_BASE)
      .with(query: { i: 'tt1375666', apikey: 'clave' })
      .to_return(headers: { 'Content-Type' => 'application/json' },
                 body: { Title: 'Inception', Plot: 'Un ladrón que roba secretos',
                         Response: 'True' }.to_json)

    expect(conector.resumen_de('tt1375666')).to eq('Un ladrón que roba secretos')
  end

  it 'no deberia devolver resumen si OMDb no conoce el identificador' do
    stub_request(:get, ConectorCatalogo::URL_BASE)
      .with(query: { i: 'tt9999999', apikey: 'clave' })
      .to_return(headers: { 'Content-Type' => 'application/json' },
                 body: { Response: 'False', Error: 'Incorrect IMDb ID.' }.to_json)

    expect(conector.resumen_de('tt9999999')).to be_nil
  end

  it 'no deberia devolver resumen si OMDb no tiene la sinopsis del contenido' do
    stub_request(:get, ConectorCatalogo::URL_BASE)
      .with(query: { i: 'tt0000001', apikey: 'clave' })
      .to_return(headers: { 'Content-Type' => 'application/json' },
                 body: { Title: 'Película Inédita', Plot: 'N/A', Response: 'True' }.to_json)

    expect(conector.resumen_de('tt0000001')).to be_nil
  end

  it 'no deberia devolver resumen si OMDb no responde' do
    stub_request(:get, ConectorCatalogo::URL_BASE)
      .with(query: { i: 'tt1375666', apikey: 'clave' })
      .to_timeout

    expect(conector.resumen_de('tt1375666')).to be_nil
  end
end
