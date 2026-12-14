# frozen_string_literal: true

# The Reducer API shrinks images based on a publically available url.
# In contrast, the Post Reducer API shrinks images by uploading them.
module ShortPixel
  class ReducerResource < Resource
    attr_reader :params

    def call(**params)
      @params = params
      response = post_request("reducer.php", @params)
      body = extract_body(response)
      Reducer.from_response(body)
    end

    def recall
      call(**params)
    end
  end
end
