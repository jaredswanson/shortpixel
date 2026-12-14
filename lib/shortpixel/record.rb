# frozen_string_literal: true

module ShortPixel
  module Record
    def self.build(value)
      case value
      when Hash then Data.define(*value.keys.map(&:to_sym)).new(**value.to_h { |key, val| [key.to_sym, build(val)] })
      when Array then value.map { |item| build(item) }
      else value
      end
    end
  end
end
