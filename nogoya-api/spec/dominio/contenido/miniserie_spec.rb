require_relative '../../../dominio/contenido/contenido_episodico/miniserie'
require_relative '../../../dominio/contenido/episodio'
require_relative '../../../dominio/usuario'
require_relative '../../../dominio/chat'
require_relative '../../../dominio/calificacion'
require_relative '../../../dominio/reportes/reporte_likes_dislikes'
require_relative '../../doubles/repositorio_calificaciones_mock'

describe 'Miniserie' do
  let(:repositorio_calificaciones) { RepositorioCalificacionesMock.new }
  let(:usuario) { Usuario.new('juan@mail.com', Chat.new(123), 'Juan', 'Perez') }
  let(:miniserie_de_cinco_capitulos) do
    miniserie = Miniserie.new('MINI001', 'Chernobyl', 'Drama', 2019)
    (1..5).each do |numero|
      miniserie.agregar_episodio(Episodio.new("CAP10#{numero}", numero, "Capítulo #{numero}",
                                              nil, Date.new(2020, 1, 1)))
    end
    miniserie
  end

  def calificar(usuario, miniserie, cantidad_de_capitulos, puntaje)
    miniserie.episodios.first(cantidad_de_capitulos).each do |episodio|
      repositorio_calificaciones.save(Calificacion.new(usuario, episodio, puntaje))
    end
  end

  it 'deberia reportar 1 like si se califico el 60% de los capitulos con promedio >= 4' do
    calificar(usuario, miniserie_de_cinco_capitulos, 3, 4)

    reporte_esperado = ReporteLikesDislikes.new(miniserie_de_cinco_capitulos, 1, 0)
    expect(miniserie_de_cinco_capitulos.reportar_likes_dislikes(repositorio_calificaciones))
      .to eq(reporte_esperado)
  end

  it 'deberia reportar 0 likes si se califico menos del 60% de los capitulos' do
    calificar(usuario, miniserie_de_cinco_capitulos, 2, 5)

    reporte_esperado = ReporteLikesDislikes.new(miniserie_de_cinco_capitulos, 0, 0)
    expect(miniserie_de_cinco_capitulos.reportar_likes_dislikes(repositorio_calificaciones))
      .to eq(reporte_esperado)
  end

  it 'deberia reportar 1 dislike si se califico el 60% de los capitulos con promedio <= 2' do
    calificar(usuario, miniserie_de_cinco_capitulos, 3, 2)

    reporte_esperado = ReporteLikesDislikes.new(miniserie_de_cinco_capitulos, 0, 1)
    expect(miniserie_de_cinco_capitulos.reportar_likes_dislikes(repositorio_calificaciones))
      .to eq(reporte_esperado)
  end

  it 'deberia reportar 0 likes si se califico el 60% de los capitulos con promedio menor a 4' do
    calificar(usuario, miniserie_de_cinco_capitulos, 3, 3)

    reporte_esperado = ReporteLikesDislikes.new(miniserie_de_cinco_capitulos, 0, 0)
    expect(miniserie_de_cinco_capitulos.reportar_likes_dislikes(repositorio_calificaciones))
      .to eq(reporte_esperado)
  end

  it 'deberia crearse con su identificador, título, género y año' do
    miniserie = Miniserie.new('MINI001', 'Gambito de Dama', 'Drama', 2020)

    expect(miniserie).to have_attributes(identificador: 'MINI001', titulo: 'Gambito de Dama',
                                         genero: 'Drama', anio: 2020)
  end

  it 'deberia ser de tipo miniserie' do
    miniserie = Miniserie.new('MINI001', 'Gambito de Dama', 'Drama', 2020)

    expect(miniserie.tipo).to eq('miniserie')
  end

  it 'deberia agregar un episodio' do
    miniserie = Miniserie.new('MINI001', 'Gambito de Dama', 'Drama', 2020)
    episodio = Episodio.new('MEP004', 4, 'Medio juego', nil, Date.new(2020, 1, 1))

    miniserie.agregar_episodio(episodio)

    expect(miniserie.episodios).to eq([episodio])
  end

  it 'deberia rechazar crear una miniserie con identificador inválido' do
    expect do
      Miniserie.new('MINI-001', 'Gambito de Dama', 'Drama', 2020)
    end.to raise_error(IdentificadorInvalidoError)
  end

  it 'deberia rechazar crear una miniserie con datos obligatorios faltantes' do
    expect do
      Miniserie.new('MINI002', '', 'Drama', 2020)
    end.to raise_error(DatosObligatoriosFaltantesError)
  end

  it 'deberia rechazar crear una miniserie con año que no es un número' do
    expect do
      Miniserie.new('MINI003', 'Gambito de Dama', 'Drama', 'dos mil veinte')
    end.to raise_error(AnioInvalidoError)
  end

  it 'no deberia ser individualmente visualizable' do
    miniserie = Miniserie.new('MINI001', 'Gambito de Dama', 'Drama', 2020)

    expect(miniserie.es_individualmente_visualizable?).to be false
  end
end
