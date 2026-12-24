# Rate limiting configuration using Rack::Attack.
# Protects against brute force and abuse.
class Rack::Attack
  def self.client_ip(req)
    req.get_header("HTTP_CF_CONNECTING_IP") || req.ip
  end

  # Throttle all requests by IP (100 requests per minute)
  throttle("req/ip", limit: 100, period: 1.minute) do |req|
    client_ip(req)
  end

  # Block suspicious requests
  blocklist("block/bad-requests") do |req|
    # Block requests with suspicious patterns
    req.path.include?("..") || req.path.include?("//")
  end

  # Custom response for throttled requests
  self.throttled_responder = lambda do |req|
    [
      429,
      { "Content-Type" => "application/json" },
      [ { error: "Rate limit exceeded. Please try again later." }.to_json ]
    ]
  end
end
