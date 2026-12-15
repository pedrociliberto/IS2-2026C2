require 'integration_helper'
require_relative '../../dominio/chat'
require_relative '../../dominio/usuario'

describe 'RepositorioUsuarios', :integration do
  let(:chat) { Chat.new(123) }
  let(:usuario) { Usuario.new('juan.perez@gmail.com', chat, 'Juan', 'Perez') }

  it 'se crea un usuario con nombre, apellido, chat y email' do
    expect(usuario.nombre).to eq('Juan')
    expect(usuario.apellido).to eq('Perez')
    expect(usuario.email).to eq('juan.perez@gmail.com')
    expect(usuario.chat).to eq(chat)
  end

  it 'no deberia poder crearse sin chat' do
    expect { Usuario.new('juan@test.com', nil, 'Juan', 'Perez') }
      .to raise_error(UsuarioSinChatError)
  end

  it 'deberia fallar creación cuando el email no tiene arroba' do
    expect do
      Usuario.new('juan.perezgmail.com', chat, 'Juan', 'Perez')
    end.to raise_error('Formato de correo electrónico inválido')
  end

  it 'deberia fallar creación cuando el email no tiene dominio' do
    expect do
      Usuario.new('juan.perez@', chat, 'Juan', 'Perez')
    end.to raise_error('Formato de correo electrónico inválido')
  end

  it 'deberia fallar creación cuando el email no tiene nombre de usuario' do
    expect do
      Usuario.new('@gmail.com', chat, 'Juan', 'Perez')
    end.to raise_error('Formato de correo electrónico inválido')
  end

  it 'deberia fallar creación cuando el nombre está vacío' do
    expect do
      Usuario.new('juan.perez@gmail.com', chat, '', 'Perez')
    end.to raise_error('El nombre debe ser una cadena válida')
  end

  it 'deberia fallar creación cuando el apellido está vacío' do
    expect do
      Usuario.new('juan.perez@gmail.com', chat, 'Juan', '')
    end.to raise_error('El apellido debe ser una cadena válida')
  end

  it 'deberia fallar creación cuando el nombre está compuesto únicamente por espacios en blanco' do
    expect do
      Usuario.new('juan.perez@gmail.com', chat, '   ', 'Perez')
    end.to raise_error('El nombre debe ser una cadena válida')
  end

  it 'deberia fallar creación cuando el nombre contiene números' do
    expect do
      Usuario.new('juan.perez@gmail.com', chat, 'Juan123', 'Perez')
    end.to raise_error('Ni el nombre ni el apellido pueden contener números')
  end

  it 'deberia fallar creación cuando el apellido contiene números' do
    expect do
      Usuario.new('juan.perez@gmail.com', chat, 'Juan', 'Perez2')
    end.to raise_error('Ni el nombre ni el apellido pueden contener números')
  end

  it 'deberia fallar creación cuando el correo ya está registrado' do
    repositorio_usuarios = double('RepositorioUsuarios')
    allow(repositorio_usuarios)
      .to receive(:buscar_por_email).with('juan.perez@gmail.com')
      .and_return(Usuario.new('juan.perez@gmail.com', chat, 'Juan', 'Perez'))
    expect do
      Usuario.crear_para('juan.perez@gmail.com', chat, 'Juan', 'Perez', repositorio_usuarios)
    end.to raise_error('El correo electrónico ya está registrado')
  end

  it 'deberia fallar creación cuando el correo ya está registrado ' \
   'en diferente combinación de mayúsculas y minúsculas' do
    repositorio_usuarios = double('RepositorioUsuarios')
    allow(repositorio_usuarios)
      .to receive(:buscar_por_email).with('juan.perez@gmail.com')
      .and_return(Usuario.new('juan.perez@gmail.com', chat, 'Juan', 'Perez'))
    expect do
      Usuario.crear_para('JUAN.PEREZ@GMAIL.COM', chat, 'Juan', 'Perez', repositorio_usuarios)
    end.to raise_error('El correo electrónico ya está registrado')
  end

  it 'deberia actualizar su estado' do
    usuario.actualizar_estado(:calificando)
    expect(usuario.estado).to eq(:calificando)
  end
end
