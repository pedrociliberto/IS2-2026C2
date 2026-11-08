require 'spec_helper'
require 'web_mock'
require_relative '../dominio/conector_api'

describe 'ConectorApi' do
  let(:url_base) { 'http://fake_url.com' }
  let(:conector_api) { ConectorApi.new(url_base) }

  it 'deberia devolver nil cuando el usuario no existe en la api' do
    stub = stub_request(:get, "#{url_base}/usuarios/123").to_return(status: 404)

    resultado = conector_api.recuperar_usuario_con_chat_id(123)

    expect(resultado).to be_nil
    expect(stub).to have_been_requested
  end
end
