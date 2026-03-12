class InvitationsController < ApplicationController
  def show
    @token = params[:token]
    @invitation = find_invitation(@token)
    return if @invitation&.active?

    render plain: "Invitation is invalid or expired", status: :not_found
  end

  def create
    result = Invitations::Accept.call(
      token: params[:token],
      password: invitation_params[:password],
      password_confirmation: invitation_params[:password_confirmation]
    )

    unless result.success?
      @token = params[:token]
      @invitation = find_invitation(@token)
      flash.now[:alert] = result.errors.join(", ")
      return render :show, status: :unprocessable_entity
    end

    sign_in(result.user)
    redirect_to root_path, notice: "Account created successfully."
  end

  private

  def find_invitation(token)
    Invitation.find_by(token_digest: Invitation.digest_token(token.to_s))
  end

  def invitation_params
    params.require(:invitation).permit(:password, :password_confirmation)
  end
end
