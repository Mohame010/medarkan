# Email OTP through EmailJS

The app invokes this function before authentication. The function generates a
Supabase Auth email OTP, enforces the database rolling-window limit, and sends
the code through EmailJS. EmailJS credentials never reach Flutter.

## Production setup

1. Create an EmailJS service and template. Configure the template recipient as
   `{{to_email}}` and use `{{otp}}`, `{{app_name}}`, and `{{expires_in}}` in the
   message body.
2. Apply the database migration:

   ```sh
   supabase db push
   ```

3. Store the provider configuration as Edge Function secrets:

   ```sh
   supabase secrets set EMAILJS_SERVICE_ID=service_xxx
   supabase secrets set EMAILJS_TEMPLATE_ID=template_xxx
   supabase secrets set EMAILJS_PUBLIC_KEY=your_public_key
   supabase secrets set EMAILJS_PRIVATE_KEY=your_private_key
   ```

   Supabase injects its server secret automatically; do not copy a service-role
   or secret key into Flutter or commit it to an env file.

4. Deploy the function:

   ```sh
   supabase functions deploy send-email-otp --no-verify-jwt
   ```

`verify_jwt` is disabled because OTP is requested before a user session exists.
The endpoint accepts only one normalized email field, while the authoritative
rate limit is enforced atomically in Postgres.

## Local development

Copy `supabase/functions/.env.example` to `supabase/functions/.env`, replace the
placeholder values, and never commit that file. Run the handler tests with:

```sh
deno test supabase/functions/send-email-otp/handler_test.ts
```
