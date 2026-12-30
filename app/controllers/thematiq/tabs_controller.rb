# frozen_string_literal: true

module Thematiq
  # The tabs in the top bar, set by a person for themselves by dragging (Shell::LaunchpadMenu). No permission: it changes
  # nothing but that person's own bar, and it names no user.
  #
  #   POST /thematiq/tabs  { "tabs": ["files", "mail", "projects"] }
  class TabsController < ApplicationController
    before_action :require_login
    authorization_checked! :update

    def update
      return render_404 unless OpenProject::Thematiq::Shell.launchpad_start?
      return head(:service_unavailable) unless PersonalTabs.ready?
      return head(:bad_request) unless params[:tabs].is_a?(Array)

      render json: { tabs: PersonalTabs.choose(User.current, params[:tabs]) }
    end
  end
end
