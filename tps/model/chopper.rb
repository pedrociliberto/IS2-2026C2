class Chopper
  def chop(position, array)
    if array.empty?
      -1
    else
      array.index(position) || -1
    end
  end

  def sum(array)
    if array.empty?
      'vacio'
    else
      total = array.sum
      return 'demasiado grande' if total > 99

      result = ''
      total_digits = total.to_s.chars.map(&:to_i)

      total_digits.each do |digit|
        result += "#{word_for_digit(digit)},"
      end
      result.chop
    end
  end
end

private

def word_for_digit(digit)
  words = %w[cero uno dos tres cuatro cinco seis siete ocho nueve]
  words[digit] || ''
end
