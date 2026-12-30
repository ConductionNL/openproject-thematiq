# frozen_string_literal: true

module API
  module V3
    module Thematiq
      # The apps in the bar of the person who asks, so Thematiq for Nextcloud can keep its bar and this one the same.
      # Nextcloud calls it for that person, with the token of the OpenProject integration. The plugin calls nobody.
      #
      #   GET  /api/v3/thematiq_bar                          the apps, or null when the person never changed the bar
      #   POST /api/v3/thematiq_bar  { "apps": ["files"] }   replaces them
      #   POST /api/v3/thematiq_bar  { "name": "Anna" }      the name this person has in Nextcloud, for their own bar
      #
      # Apps have the names Nextcloud gives them. See docs/api.md.
      class BarAPI < ::API::OpenProjectAPI
        resources :thematiq_bar do
          helpers do
            def bar
              own = ::Thematiq::PersonalTabs.row_of(current_user)
              menu = ::OpenProject::Thematiq::Shell::LaunchpadMenu
              { _type: "ThematiqBar", apps: own&.keys_in_order && menu.to_apps(own.keys_in_order), name: own&.display_name, known: menu.to_apps(menu.keys),
                changedAt: (own.updated_at if own&.keys_in_order)&.utc&.iso8601(6) }
            end
          end

          after_validation do
            authorize_logged_in
            raise ::API::Errors::NotFound.new unless ::OpenProject::Thematiq::Shell.launchpad_start? && ::Thematiq::PersonalTabs.ready?
          end

          get { bar }

          post do
            raise ::API::Errors::BadRequest.new("apps is not a list") unless params[:apps].nil? || params[:apps].is_a?(Array)
            raise ::API::Errors::BadRequest.new("name is not text") unless params[:name].nil? || params[:name].is_a?(String)
            raise ::API::Errors::BadRequest.new("apps or name is missing") if params[:apps].nil? && params[:name].nil?

            menu = ::OpenProject::Thematiq::Shell::LaunchpadMenu
            ::Thematiq::PersonalTabs.choose(current_user, menu.from_apps(params[:apps])) if params[:apps]
            ::Thematiq::PersonalTabs.rename(current_user, params[:name]) if params[:name]
            status 200
            bar
          end
        end
      end
    end
  end
end
