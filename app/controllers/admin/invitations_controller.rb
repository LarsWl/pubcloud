module Admin
  class InvitationsController < BaseController
    def index
      @invitations = Invitation.order(created_at: :desc).limit(100)
    end

    def new
      @invitation = Invitation.new
    end

    def create
      result = Invitations::Issue.call(
        invited_by: current_user,
        email: invitation_params[:email],
        global_role: invitation_params[:global_role].presence || :user
      )

      redirect_to(
        admin_invitations_path,
        notice: "Invite link: #{accept_invitation_url(token: result.token)}"
      )
    rescue ActiveRecord::RecordInvalid => e
      @invitation = Invitation.new(invitation_params)
      flash.now[:alert] = e.record.errors.full_messages.join(", ")
      render :new, status: :unprocessable_entity
    end

    private

    def invitation_params
      params.require(:invitation).permit(:email, :global_role)
    end
  end
end
