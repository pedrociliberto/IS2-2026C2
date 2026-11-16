require 'webmock/rspec'
require_relative '../../conectores/conector_clima/conector_clima'

describe 'ConectorClima' do
  let(:url_base) { ConectorClima::URL_BASE }
  let(:latitud) { -34.6037 }
  let(:longitud) { -58.3816 }
  let(:conector) { ConectorClima.new(url_base, latitud, longitud) }

  it 'deberia obtener true si hay precipitaciones actuales' do
    stub_request(:get, "#{url_base}/v1/forecast")
      .with(query: { latitude: latitud, longitude: longitud, current: 'precipitation' })
      .to_return(headers: { 'Content-Type' => 'application/json' },
                 body: { current: { precipitation: 2.5 } }.to_json)

    expect(conector.lloviendo?).to be true
  end

  it 'deberia devolver false si no hay precipitaciones actuales' do
    stub_request(:get, "#{url_base}/v1/forecast")
      .with(query: { latitude: latitud, longitude: longitud, current: 'precipitation' })
      .to_return(headers: { 'Content-Type' => 'application/json' },
                 body: { current: { precipitation: 0.0 } }.to_json)

    expect(conector.lloviendo?).to be false
  end

  it 'deberia devolver false si la respuesta no contiene datos de clima actual' do
    stub_request(:get, "#{url_base}/v1/forecast")
      .with(query: { latitude: latitud, longitude: longitud, current: 'precipitation' })
      .to_return(headers: { 'Content-Type' => 'application/json' },
                 body: {}.to_json)

    expect(conector.lloviendo?).to be false
  end

  it 'deberia devolver false si Open-Meteo no responde' do
    stub_request(:get, "#{url_base}/v1/forecast")
      .with(query: { latitude: latitud, longitude: longitud, current: 'precipitation' })
      .to_timeout

    expect(conector.lloviendo?).to be false
  end

  it 'deberia devolver false si Open-Meteo devuelve un error HTTP' do
    stub_request(:get, "#{url_base}/v1/forecast")
      .with(query: { latitude: latitud, longitude: longitud, current: 'precipitation' })
      .to_return(status: 500, body: 'Internal Server Error')

    expect(conector.lloviendo?).to be false
  end
end
