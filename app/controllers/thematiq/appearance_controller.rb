# frozen_string_literal: true

module Thematiq
  # A shared light or dark choice (sco-suite-wide-appearance): another product, such as Nextcloud with thematiq, links a
  # signed-in person here to set their own OpenProject choice the same way, and back. No connection between the products:
  # only a link the person follows. Off until an administrator turns it on; it changes nothing but that person's choice.
  #
  #   GET /thematiq/appearance?mode=light|dark|system&return_to=<a path here, or an address under the Nextcloud address>
  class AppearanceController < ApplicationController
    before_action :require_login
    authorization_checked! :show

    MODES = { "light" => "light", "dark" => "dark", "system" => "sync_with_os" }.freeze

    # state-changing-get: another product links a signed-in person here to set their own light or dark choice, and a
    # link cannot carry a POST. It changes nothing but that person's own theme, is off until an administrator turns it on,
    # and only sends the person back to a path here or an address under the Nextcloud address.
    def show
      store = OpenProject::Thematiq::Store.new
      return render_404 unless store.appearance_link_enabled?

      theme = MODES[params[:mode].to_s]
      return render_400 unless theme

      preference = User.current.pref
      preference.theme = theme
      preference.save
      redirect_to safe_return_to(store), allow_other_host: true
    end

    private

    # Only a path on this OpenProject, or an address under the Nextcloud address the administrator gave. Else home.
    def safe_return_to(store)
      target = params[:return_to].to_s
      return target if target.start_with?("/") && !target.start_with?("//") && !target.include?("\\") && target.length <= 500

      nextcloud = store.nextcloud_url
      return target if nextcloud && target.start_with?("#{nextcloud.chomp('/')}/") && target.length <= 500 && !target.match?(/[\s<>"]/)

      home_path
    end
  end
end
