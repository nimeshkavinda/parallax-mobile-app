---
title: Parallax selection test brief (Mobile App Developer)
description: What Parallax asks for in the Flutter take-home, its deadline, deliverables and code-quality suggestions, each cited to the email.
template: document
ingested: 2026-12-11
source: ../raw/2026-12-11-parallax-selection-test-brief.txt
---

# Parallax selection test brief (Mobile App Developer)

## Summary

An email from Parallax Technologies (Pvt) Ltd's HR team ("Team HR", hr@parallax.lk), sent Friday 2026-12-11 at 17:49 +0530, setting the selection test for the Mobile App Developer post (header; opening lines). It asks for a Flutter app that gives "insights about the shipping progress of their customer orders", built from the requirements in the email and a Figma design file (Objective). It lists required features, general instructions, and code-quality suggestions, and says the app will have to be demonstrated at interview (closing lines).

## Key points

Required features ("Requirement" section):

- **Login screen**
  - A loading page with the merchant logo.
  - Login with merchant account details, using email and password fields.
- **Dashboard view.** Widgets for:
  - order statistics
  - finance statistics
  - status statistics
  - The email adds: "Be mindful when choosing proper widget components from a suitable UI library."
- **Orders section**
  - View orders by status: "Display orders separately based on their status."
  - Download orders as Excel files. "(You can use *firestore *to store the excel)"
  - View remarks on orders, and add new ones.
- **Order location tracking**
  - "You can implement a location API service like Google Maps API to illustrate the way how the order being transported."
  - The UI here is the candidate's to design, but "should adhere to standards provided within Figma".
- **Push notifications**
  - "Implement a push notification service using a Firebase Services when an order being updated to a new status."
  - "You might need a specific API to update order status using postman or such service."

General instructions ("General Instructions" section):

- **Framework:** Flutter.
- **Backend:** "Utilize Postman Mock Server or a similar tool for simulating backend services", and link the mock server in the README.
- **Design reference:** the Figma file "Assignment-for-App-Candidate", linked in the email, should "guide the development process and ensure alignment with the UI/UX requirements".

Code-quality suggestions ("Suggestions to Improve Code Quality"). The email frames these as suggestions, not requirements:

- **Design pattern:** BLoC, MVC or MVVM, with business logic kept separate from UI components.
- **State management:** "solutions like Bloc".
- **Error handling:** user-friendly error messages.
- **Maintainability:** "Thoroughly comment on your code".
- **Testing:** unit tests for critical parts of the codebase.

## Asks and obligations

- **Deadline:** submit "within the *next three days*" (opening paragraph), restated as "*Time Frame : 3 days*". Counted from the send date, that is Monday 2026-12-14.
- **Where to submit:** to hr@parallax.lk (opening paragraph).
- **What to submit** (Submission):
  - the complete source code in "a publicly accessible *GitHub repository*"
  - a setup guide
  - "a brief detailing the implementation approach and any challenges faced"
- **README must include** (Documentation; Backend): setup instructions, including how to configure the mock server, and a link to the mock server.
- **Partial work:** a partial submission is allowed, "*but please mention covered and uncovered aspects separately from the initial requirement on the readme file.*" (NOTE)
- **Demo:** "This app should be functional as it will be mandatory to demonstrate if you proceed through your interview process" (closing lines).
- **Questions:** clarifications by email to hr@parallax.lk (closing lines).

After submission, Parallax's evaluation team reviews the work and schedules interviews for selected candidates (closing lines).

## Unclear in the source

- **When the three days start and end.** The email says "next three days" without an end date or time. 2026-12-14 is counted from the send date.
- **Where the brief goes.** The Submission line asks for "a brief detailing the implementation approach and any challenges faced", but doesn't say whether it belongs in the README or in a separate document.
- **Storing Excel files in Firestore.** The email suggests Firestore "to store the excel" without saying how a file is meant to be stored there.
- **Which merchant's logo.** "Merchant logo" names no merchant. The Figma may show one.
- **The email arrived twice,** 22 seconds apart, with identical text (header).
