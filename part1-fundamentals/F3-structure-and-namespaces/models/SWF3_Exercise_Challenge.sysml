package SWF3_Exercise_Challenge {
    private import ScalarValues::*;

    // All elements are in one flat package. Reorganise them.
    //
    // TODO 1: Move the shared types (AuthMethod) into a package "Common".
    // TODO 2: Move Database and Cache into a package "Platform".
    // TODO 3: Move IdentityService and AuthSystem into a package "Identity".
    //         Use private imports so that each package can see what it needs.
    // TODO 4: Give IdentityService the short name <IDS> and add the alias
    //         "Auth" for it.
    // TODO 5: Make the multiplicities explicit:
    //         - between 1 and 4 token signers
    //         - zero or one cache
    //         - exactly one user database, used by reference (not owned)
    // TODO 6: Make "issuer" a constant attribute.

    enum def AuthMethod {
        enum password;
        enum oauth;
        enum passkey;
    }

    part def Database;
    part def Cache;
    part def TokenSigner;

    part def IdentityService {
        attribute issuer : String;
        attribute methods : AuthMethod [*];
        part signers : TokenSigner;
        part cache : Cache;
        part userDb : Database;
    }

    part def AuthSystem {
        part userStore : Database;
        part identity : IdentityService;
    }
}
