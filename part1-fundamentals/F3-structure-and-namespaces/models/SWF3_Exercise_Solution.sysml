package SWF3_Exercise_Solution {

    package Common {
        public import ScalarValues::*;

        enum def AuthMethod {
            enum password;
            enum oauth;
            enum passkey;
        }
    }

    package Platform {
        part def Database;
        part def Cache;
    }

    package Identity {
        private import Common::*;
        private import Platform::*;

        part def TokenSigner;

        part def <IDS> IdentityService {
            constant attribute issuer : String;
            attribute methods : AuthMethod [*];
            part signers : TokenSigner [1..4];
            part cache : Cache [0..1];
            ref part userDb : Database [1];
        }

        alias Auth for IdentityService;

        part def AuthSystem {
            part userStore : Database;
            part identity : Auth {
                ref part :>> userDb = userStore;
            }
        }
    }
}
