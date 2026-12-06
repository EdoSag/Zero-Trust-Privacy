# Account list: where it comes from and its licence

`accounts.json` is derived from the site list of
[JustDeleteMe](https://github.com/jdm-contrib/jdm) (`_data/sites.json`),
fetched on 2026-12-06.

It is used under the MIT License:

```
The MIT License (MIT)

Copyright (c) 2013-2020 Robb Lewis, The JDM Contrib Team, & various contributors

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## What was changed

`tool/build_account_list.dart` makes the file from `sites.json`:

- kept: each site's name, deletion page, difficulty, English notes (and
  Hebrew notes where there are any), email address and domains;
- left out: notes and pages in other languages, and pages that are not web
  addresses;
- sorted by name.

The app never fetches the list. It is matched against the services in
Breach watch, and searched, on the phone.
