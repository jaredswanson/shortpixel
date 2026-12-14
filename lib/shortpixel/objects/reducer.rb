# frozen_string_literal: true

module ShortPixel
  Reducer = Data.define(:results) do
    def self.from_response(body)
      new(results: Record.build(body))
    end
  end
end
