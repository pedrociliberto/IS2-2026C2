class RepositorioMiListaMock
  def initialize
    @listas = []
  end

  def save(mi_lista)
    @listas << mi_lista unless @listas.include?(mi_lista)
    mi_lista
  end

  def buscar_por_usuario(usuario)
    @listas.find { |mi_lista| mi_lista.usuario == usuario } || MiLista.new(usuario)
  end
end
