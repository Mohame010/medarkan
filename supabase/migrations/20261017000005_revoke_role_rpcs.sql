-- Migration: 20261017000005_revoke_role_rpcs
--
-- Revoke execute grants on public.add_my_role and public.remove_my_role (and
-- their private implementations) from the authenticated role.
--
-- Background: these RPCs were originally exposed so that the Flutter app could
-- persist the role selected during onboarding after OTP verification.  That
-- path was never wired up: SyncPendingRoleUseCase was dead code (never
-- registered in DI, never called from any cubit or screen).  Role assignment
-- now happens exclusively through the registration RPCs
-- (register_as_practitioner, register_as_pharmacy_owner) which are security-
-- definer functions in the private schema.  One role per account is enforced by
-- those RPCs; add_my_role and remove_my_role are no longer part of any
-- supported flow.

revoke execute on function public.add_my_role(text) from authenticated;
revoke execute on function public.remove_my_role(text) from authenticated;
revoke execute on function private.add_my_role(text) from authenticated;
revoke execute on function private.remove_my_role(text) from authenticated;
