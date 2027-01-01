# frozen_string_literal: true

module OpenProject
  module Thematiq
    # The limits on the two endpoints that take a token: the setup another instance pulls with a share key, and the
    # metrics a scraper reads with a bearer token. One source that sends more than the limit in a minute gets 429
    # from the next request on, so a key cannot be guessed by asking again and again (ADR-146, decision 7).
    #
    # The rules are registered on Rack::Attack, which OpenProject ships. Without it the plugin adds no limit and
    # OpenProject's own throttling, when an operator turned it on, is the only one.
    module Throttles
      PERIOD = 60

      # name, path the rule watches (as a suffix, so a relative URL root does not matter) and requests per minute.
      # The metrics limit leaves room for a scraper that asks every 15 seconds.
      RULES = [
        { name: "thematiq/setup", path: "/thematiq/api/v1/setup", limit: 20 },
        { name: "thematiq/metrics", path: "/thematiq/metrics", limit: 30 }
      ].freeze

      module_function

      # The source of a request the rule watches, or nil when the request is for another address.
      def source(rule, request)
        request.ip if request.path.to_s.end_with?(rule[:path])
      end

      # Registers every rule on a Rack::Attack class; returns the names it registered.
      def register(rack_attack)
        RULES.map do |rule|
          rack_attack.throttle(rule[:name], limit: rule[:limit], period: PERIOD) { |request| source(rule, request) }
          rule[:name]
        end
      end
    end
  end
end
