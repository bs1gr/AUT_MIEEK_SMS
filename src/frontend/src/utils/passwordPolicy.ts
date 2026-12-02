/**
 * The one password rule, as the backend enforces it (schemas/auth.py: 8–128 characters,
 * _validate_password_strength: no whitespace, an uppercase and a lowercase letter, a digit and
 * a symbol). Every password form checks it before sending, so the user sees what is missing
 * instead of a server error. The SMS Lite installer applies the same rule to its admin password.
 *
 * Letters and digits follow Unicode, as Python's isupper/islower/isdigit/isalnum do: a Greek
 * capital counts as an uppercase letter.
 */
export const PASSWORD_MIN_LENGTH = 8;
export const PASSWORD_MAX_LENGTH = 128;

/** Translation keys (controlPanel namespace) of the requirements, in display order. */
export type PasswordRequirementKey =
  | 'passwordLength'
  | 'passwordUppercase'
  | 'passwordLowercase'
  | 'passwordNumber'
  | 'passwordSpecial'
  | 'passwordNoSpaces';

export function unmetPasswordRequirements(password: string): PasswordRequirementKey[] {
  const unmet: PasswordRequirementKey[] = [];
  if (password.length < PASSWORD_MIN_LENGTH || password.length > PASSWORD_MAX_LENGTH) unmet.push('passwordLength');
  if (!/\p{Lu}/u.test(password)) unmet.push('passwordUppercase');
  if (!/\p{Ll}/u.test(password)) unmet.push('passwordLowercase');
  if (!/\p{Nd}/u.test(password)) unmet.push('passwordNumber');
  if (!/[^\p{L}\p{N}\s]/u.test(password)) unmet.push('passwordSpecial');
  if (/\s/u.test(password)) unmet.push('passwordNoSpaces');
  return unmet;
}

/**
 * Passwords published in this (public) repository: the server refuses every one of them as a new
 * password of one's own, in any letter case (backend security/default_passwords.py). They meet
 * every requirement above, so without this list the form sent them and showed a bare 400.
 * test_published_default_passwords_frontend.py keeps the two lists equal.
 */
export const PUBLISHED_DEFAULT_PASSWORDS: readonly string[] = [
  'AdminPassword123!',
  'YourSecurePassword123!',
  'ChangeMe123!',
  'Qw9E4rT7yU2iO5pA1sD8fG6hJ3kL0zX_',
  'change-me-generated-on-first-run',
];
const PUBLISHED_LOWERED = new Set(PUBLISHED_DEFAULT_PASSWORDS.map((p) => p.toLowerCase()));

export function isPublishedDefaultPassword(password: string): boolean {
  return password.length > 0 && PUBLISHED_LOWERED.has(password.toLowerCase());
}
