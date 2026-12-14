# frozen_string_literal: true

module ShortPixel
  class Resource
    attr_reader :client

    ERRORS = {
      -102 => "Invalid URL. Please make sure the URL is properly urlencoded and points to a valid image file.",
      -105 => "URL is missing for the call.",
      -106 => "URL is inaccessible from our server(s) due to access restrictions.",
      -107 => "Too many URLs in a POST, maximum allowed has been exceeded.",
      -108 => "Invalid user used for optimizing images from a particular domain.",
      -109 => "The uploaded files are not present. If the urllist is present instead, the message asks to use the " \
              "Reducer API URL. The error will also be returned in case neither file_paths nor file_urls parameter " \
              "is present",
      -110 => "Upload error",
      -111 => "File too big",
      -112 => "Generic server error (details in the message field) ",
      -113 => "Too many inaccessible URLs from the same domain, please check accessibility and try again.",
      -115 => "Uploaded files are missing.",
      -201 => "Invalid image format.",
      -202 => "Invalid image or unsupported image format.",
      -203 => "Could not download file.",
      -204 => "The file couldn't be optimized, possibly timedout.",
      -205 => "The file's width and/or height is too big.",
      -301 => "The file is larger than the remaining quota.",
      -302 => "The file is no longer available.",
      -303 => "Internal API error: the file was not written on disk.",
      -304 => "Internal API Error - could not create user upload space. Please contact support if you encounter " \
              "this error.",
      -305 => "Internal API error: Unknown, details usually in message.",
      -401 => "Invalid API key. Please check that the API key is the one provided to you.",
      -403 => "Quota exceeded. You need to subscribe to a larger plan or to buy an additional one time package to " \
              "increase your quota.",
      -404 => "The maximum number of URLs in the optimization queue reached. Please try again in a minute.",
      -500 => "API is in maintenance mode. Please come back later."
    }.freeze

    def initialize(client)
      @client = client
    end

    def post_request(url, body)
      client.connection.post(url, body.merge(key: client.api_key))
    end

    private

    def extract_body(response)
      body = transform_keys(JSON.parse(response.body))
      handle_response(body)
    end

    def transform_keys(obj)
      case obj
      when Array then obj.map { |item| transform_keys(item) }
      when Hash then obj.to_h { |key, val| [underscore(key.to_s), transform_keys(val)] }
      else obj
      end
    end

    def underscore(key)
      key.gsub(/([A-Z\d]+)([A-Z][a-z])/, '\\1_\\2')
         .gsub(/([a-z\d])([A-Z])/, '\\1_\\2')
         .tr("-", "_")
         .downcase
    end

    def handle_response(body)
      statuses = body.map { |png_response| png_response["status"] }.uniq
      statuses.each { |status| raise_on_error(status) }
      body
    end

    def raise_on_error(status)
      explanation = ERRORS[status["code"].to_i]
      raise Error, "#{status["message"]}; #{explanation}" if explanation
    end
  end
end
