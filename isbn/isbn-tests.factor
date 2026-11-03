USING: tools.test ;
IN: isbn

{ t } [ "0-306-40615-2" valid-isbn? ] unit-test
{ t } [ "978-0-306-40615-7" valid-isbn? ] unit-test

{ 2 } [ "0-306-40615-?" calc-isbn-10-check ] unit-test
{ 7 } [ "978-0-306-40615-?" calc-isbn-13-check ] unit-test

{ t } [ "080442957X" valid-isbn? ] unit-test
{ t } [ "0-8044-2957-X" valid-isbn? ] unit-test
{ f } [ "0804429570" valid-isbn? ] unit-test
{ f } [ "080442957" valid-isbn? ] unit-test
{ f } [ "X000000001" valid-isbn? ] unit-test
{ f } [ "X000000000009" valid-isbn? ] unit-test
{ f } [ "" valid-isbn? ] unit-test
