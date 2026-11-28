# Metadata: an open method

Copyright © 2026 Pauhu Ltd. Written and maintained by Pauhu Ltd. Free to use, copy and adapt under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), with credit to Pauhu Ltd. No tool, vendor or subscription is needed.

A practical method for describing datasets so that other people and machines can find them, read them and check them. It uses DCAT and its application profile DCAT-AP, controlled vocabularies and SHACL validation. It keeps the origin version information (or the status 'not given by origin') and the retrieval time on every record, so a reader can tell how old a fact is.

## The method

Work through the steps in order. A record that fails validation is not published, and a field with no source is left empty, not guessed.

## 1. Fix the record model

Choose DCAT and the DCAT-AP profile version you will follow. Write the version in one file. Every record names the same profile version. A change of profile version is a change to the method, so it is recorded and reviewed.

Accept when:

- one file names the DCAT and DCAT-AP versions in use;
- every record names the profile version it follows.

## 2. Set the required fields

List the fields every dataset record must carry: title, description, publisher, licence, language, at least one distribution with an access URL, the origin version (a date or version identifier the origin gives, or the status 'not given by origin') and the retrieval time. Every date field in this method follows one rule: it holds a valid date the origin gives, or it is empty and its status field says 'not given by origin'; nothing else. Issued and modified dates are also required by this method, unless the origin does not give them, in which case the status field from step 5 must say so. This is a local rule, stricter than DCAT, which does not require them. Write the list in a file the validator reads. Optional fields are listed separately, so nobody mistakes them for required ones.

Accept when:

- a record missing any required field is refused by the validator, and an empty date field is refused unless its status field says 'not given by origin'; no date is ever filled with a guess;
- the list of required fields is in one file, with its version date.

## 3. Use controlled vocabularies

Coded fields take their values from a published controlled vocabulary, such as the EU authority tables for languages, themes, file types and licences. Each value is a URI from the table. Free text in a coded field is refused. Record the table name and version, because a table can change.

Accept when:

- every coded value is found in its named table;
- a free-text value in a coded field fails the check.

## 4. Validate with SHACL

Write a SHACL shapes file for the profile and the local rules. Run it on every build. The report lists each violation with the record identifier and the shape it broke. A record with a violation is not published until it is fixed.

Accept when:

- a planted bad record fails validation, and the report names the record and the shape;
- the build stops when the report contains any violation.

## 5. Keep origin version and retrieval time

Each dataset record carries the modified date that the origin gives it in a date-typed field. When the origin gives none, that field is left empty and a separate status field says 'not given by origin'; the validator accepts an empty date field only when that status is set. It also carries the time the record was last retrieved from the origin. Both are stored as data. Any freshness date inferred from other evidence is stored in a separate field, marked as inferred with its method, and is never shown as the origin's date. The reader sees them with the record, not in a footer that can drift.

Accept when:

- a record whose origin gives no modified date has an empty modified-date field with the status 'not given by origin', and no inferred date appears in the modified-date field;
- two retrievals of an unchanged origin give the same origin version and a newer retrieval time;
- a change the origin signals by a new date or version identifier is recorded as a new origin version and logged; where the origin gives neither, a change is detected only by comparing content, and the log says so.

## 6. Describe each distribution

Each file or feed the record points to is a distribution. It names its format as a controlled value, its access URL, its byte size where the origin gives one, and a checksum where the file is held locally. A distribution that does not respond at check time is recorded as a failed check, with the time.

Accept when:

- every distribution has a format value and an access URL;
- a broken access URL is listed in the check output, not silently removed.

## 7. Publish and read back

Publish the records in the format the profile allows. Read the served copy back and compare it with the file. A difference is a failed release.

Accept when:

- the served record equals the file in every required field;
- a deliberate change in the served copy fails the read-back.

## 8. Log every change

Each record has a change log: the date, the field changed, the old and new values, and the source of the change. A record with no log entry for a change is reported.

Accept when:

- a planted edit with no log entry is reported;
- the log can rebuild the current record from its first entry.

## What each check proves and does not prove

- The SHACL check proves each record has the required shape. It does not prove the values are true.
- The vocabulary check proves each coded value is in the named table. It does not prove the table is the right one for the purpose.
- The origin version proves what the origin said at retrieval. It does not prove the origin is current or complete.
- The access check proves a URL responded at check time. It does not prove the file behind it is the one described.
- The read-back proves the served copy matches the file. It does not prove the file was correct when written.

## Done means

Done means: the profile version is fixed, every record has its required fields, coded values come from named tables, the validator passes with no violations, the origin version (or its 'not given by origin' status) and retrieval time are on every record, every distribution has a checked access URL, the served copy matches the file, and every change is logged. A record with neither its origin date nor the status 'not given by origin' is not done.

## Files to keep in the repo

    profile.md          DCAT and DCAT-AP versions in use, with the date set
    required.tsv        required and optional fields, with their version date
    vocab/              the controlled vocabulary tables used, with versions
    shapes/             SHACL shapes for the profile and local rules
    records/            one dataset record per file
    validation.log      the validator output per build
    readback.log        the served copy compared with the file, per release
    distributions.log   access-URL and byte-size check output per build, with each failed check and its time
    changes.log         one entry per field change: date, field, old value, new value, source

## Using Pauhu with this method

Pauhu is a modular AI system whose parts fit this method. It does not replace the validator, the origin check or the change log. Where a part supports it, an answer carries a source citation, its version date, the time it was retrieved and a receipt. Those records help you trace where a fact in a record came from. They do not prove the record correct. A person qualified in the field decides whether a description meets the rules that apply to it.
