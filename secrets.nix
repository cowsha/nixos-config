let
  vm = "age120g57ymavdzdsew8mdt2kefsdlgvvmpk9z03ps5czccfalv8xapqel98vj";
  thinkpad = "age1l9nkmaaytp9r7aauu62flp2dup6nzhua44uvaw6td7c0usjgavnq9jstw0";
in {
  "secrets/user_password.age".publicKeys = [ vm thinkpad ];
  "secrets/github_token.age".publicKeys  = [ vm thinkpad ];
  "secrets/nix_tokens.age".publicKeys    = [ vm thinkpad ];
}