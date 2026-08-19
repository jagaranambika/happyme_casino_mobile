// Generated from src/data/helpCenter.tsx in the web app — 6 topics, 25 articles.
// Content is transcribed verbatim so both clients answer players identically.
// Body text supports **bold** spans, rendered by HelpArticleBody.

import 'package:flutter/material.dart';

enum HelpBlockKind { paragraph, heading, bullets }

class HelpBlock {
  const HelpBlock.paragraph(this.text)
      : kind = HelpBlockKind.paragraph,
        items = const [];
  const HelpBlock.heading(this.text)
      : kind = HelpBlockKind.heading,
        items = const [];
  const HelpBlock.bullets(this.items)
      : kind = HelpBlockKind.bullets,
        text = '';

  final HelpBlockKind kind;
  final String text;
  final List<String> items;
}

class HelpArticle {
  const HelpArticle({
    required this.id,
    required this.question,
    required this.body,
  });

  final String id;
  final String question;
  final List<HelpBlock> body;
}

class HelpSection {
  const HelpSection({
    required this.id,
    required this.title,
    required this.articles,
  });

  final String id;
  final String title;
  final List<HelpArticle> articles;
}

class HelpTopic {
  const HelpTopic({
    required this.id,
    required this.title,
    required this.sub,
    required this.icon,
    required this.sections,
  });

  final String id;
  final String title;
  final String sub;
  final IconData icon;
  final List<HelpSection> sections;

  Iterable<HelpArticle> get allArticles =>
      sections.expand((s) => s.articles);
}

/// Lookup helpers, mirroring findTopic / findArticle in the web data module.
HelpTopic? findTopic(String? id) {
  if (id == null) return null;
  for (final t in kHelpTopics) {
    if (t.id == id) return t;
  }
  return null;
}

HelpArticle? findArticle(HelpTopic? topic, String? articleId) {
  if (topic == null || articleId == null) return null;
  for (final a in topic.allArticles) {
    if (a.id == articleId) return a;
  }
  return null;
}

const List<HelpTopic> kHelpTopics = [
  HelpTopic(
    id: 'account-profile',
    title: 'Account & Profile',
    sub: 'Registration, settings, identity verification',
    icon: Icons.person,
    sections: [
      HelpSection(
        id: 'my-account',
        title: 'My Account',
        articles: [
          HelpArticle(
            id: 'update-account-details',
            question: 'How can I update my account details?',
            body: [
              HelpBlock.paragraph('Keeping your account information up to date is essential for staying connected and receiving important notifications without disruption. Whether you need to update your **home address, email address, or phone number,** we\'ve got you covered.'),
              HelpBlock.paragraph('This guide will help you update your details quickly and securely.'),
              HelpBlock.paragraph('Simply follow the instructions below to make changes to your account:'),
              HelpBlock.heading('Updating your Home Address'),
              HelpBlock.paragraph('You can update your home address by accessing the Account Verification screen via the side menu. Simply click the **"Menu"** icon in the top right corner of your screen (three white lines) then click on **"Account Verification"** under the My Account drop-down option.'),
              HelpBlock.paragraph('Once you\'re in the Account Verification screen, click on **"Update Address"**; this will redirect you to a form where you can fill in your new residential address and upload a document with your full name and your new residential address.'),
              HelpBlock.heading('Your Proof of Address can be any of the following:'),
              HelpBlock.bullets(['Utility Bill', 'Government-issued documents & correspondence', 'Statement or Reference letter from financial institution (including Prepaid Bank Statements)', 'Payslip or Salary Statement', 'Notarized Lease Agreement', 'Insurance document']),
              HelpBlock.heading('The document must:'),
              HelpBlock.bullets(['Be clearly readable', 'Be issued within the last 6 months', 'Display your full name, address, and date of issue', 'Contain a full current residential address (no PO Box numbers)', 'Be a maximum file size of 25MB', 'Be an accepted format: pdf, jpg, jpeg, png']),
              HelpBlock.paragraph('Our Customer Support team will send you an email with a status update on your new residential address verification. Make sure you check the email registered with HappyMe Casino.'),
              HelpBlock.heading('Updating your Phone Number'),
              HelpBlock.paragraph('You now have the option to update your registered Phone Number by accessing the Account Details option via the side menu. Simply click the **"Menu"** icon in the top right corner of your screen (three white lines) then click on **"Account Details"** under the My Account drop-down option.'),
              HelpBlock.paragraph('Click the Pencil Icon next to the currently registered phone number then click **"Continue"** on the next prompt.'),
              HelpBlock.paragraph('Updating your registered phone number will require you to verify your new phone number via an OTP code sent to you via SMS:'),
              HelpBlock.bullets(['Enter your new phone number then click **"Send Code"**.', 'Wait and enter the OTP code you\'ll receive on the next screen then click **"Verify"**.']),
              HelpBlock.paragraph('However, should you be unable to update your phone, it may be due to a mistyped number or code, you may click on the **"Reverify/Change Phone Number"** at the bottom of the screen to go back to restart the Phone Number update process.'),
              HelpBlock.paragraph('If this does not fix the problem, please feel free to contact our Customer Support team by clicking the **"Submit a Request"** at the bottom of this page for further assistance.'),
              HelpBlock.heading('Updating your Email Address'),
              HelpBlock.paragraph('While self-service options for changing your email address aren\'t available just yet, our Customer Support team is ready to assist you.'),
              HelpBlock.paragraph('If you need to update your email address details, simply reach out to us by clicking the **Submit a Request** button at the bottom of this page or emailing us via **support@happymecasino.com** and we\'ll guide you through the process.'),
            ],
          ),
          HelpArticle(
            id: 'close-account',
            question: 'How can I close my account?',
            body: [
              HelpBlock.paragraph('Closing your account is a permanent action. Our team keeps this guide up to date so you always have the latest steps.'),
              HelpBlock.paragraph('Follow the steps below, and if you still need a hand our Customer Support crew is available 24/7 — just tap **Submit a Request** at the bottom of this page.'),
            ],
          ),
          HelpArticle(
            id: 'reset-password',
            question: 'I forgot my password. How do I reset it?',
            body: [
              HelpBlock.paragraph('Resetting your password only takes a moment. Our team keeps this guide up to date so you always have the latest steps.'),
              HelpBlock.paragraph('Follow the steps below, and if you still need a hand our Customer Support crew is available 24/7 — just tap **Submit a Request** at the bottom of this page.'),
            ],
          ),
          HelpArticle(
            id: 'push-notifications',
            question: 'How to enable Push Notifications?',
            body: [
              HelpBlock.paragraph('Push notifications keep you up to date with bonuses and account activity. Our team keeps this guide up to date so you always have the latest steps.'),
              HelpBlock.paragraph('Follow the steps below, and if you still need a hand our Customer Support crew is available 24/7 — just tap **Submit a Request** at the bottom of this page.'),
            ],
          ),
          HelpArticle(
            id: 'sweep-coins-expire',
            question: 'When do free Sweep Coins expire?',
            body: [
              HelpBlock.paragraph('Free Sweep Coins are subject to an expiry window. Our team keeps this guide up to date so you always have the latest steps.'),
              HelpBlock.paragraph('Follow the steps below, and if you still need a hand our Customer Support crew is available 24/7 — just tap **Submit a Request** at the bottom of this page.'),
            ],
          ),
        ],
      ),
      HelpSection(
        id: 'account-registration',
        title: 'Account Registration',
        articles: [
          HelpArticle(
            id: 'how-to-register',
            question: 'How do I create an account?',
            body: [
              HelpBlock.paragraph('Creating an account is quick and free. Our team keeps this guide up to date so you always have the latest steps.'),
              HelpBlock.paragraph('Follow the steps below, and if you still need a hand our Customer Support crew is available 24/7 — just tap **Submit a Request** at the bottom of this page.'),
            ],
          ),
          HelpArticle(
            id: 'verify-account',
            question: 'How do I verify my account?',
            body: [
              HelpBlock.paragraph('Account verification helps keep your account secure. Our team keeps this guide up to date so you always have the latest steps.'),
              HelpBlock.paragraph('Follow the steps below, and if you still need a hand our Customer Support crew is available 24/7 — just tap **Submit a Request** at the bottom of this page.'),
            ],
          ),
        ],
      ),
      HelpSection(
        id: 'account-security',
        title: 'Account Security',
        articles: [
          HelpArticle(
            id: 'secure-account',
            question: 'How do I keep my account secure?',
            body: [
              HelpBlock.paragraph('Keeping your account secure is our shared priority. Our team keeps this guide up to date so you always have the latest steps.'),
              HelpBlock.paragraph('Follow the steps below, and if you still need a hand our Customer Support crew is available 24/7 — just tap **Submit a Request** at the bottom of this page.'),
            ],
          ),
          HelpArticle(
            id: 'suspicious-activity',
            question: 'I noticed suspicious activity. What should I do?',
            body: [
              HelpBlock.paragraph('If you notice anything unusual, act quickly to protect your account. Our team keeps this guide up to date so you always have the latest steps.'),
              HelpBlock.paragraph('Follow the steps below, and if you still need a hand our Customer Support crew is available 24/7 — just tap **Submit a Request** at the bottom of this page.'),
            ],
          ),
        ],
      ),
    ],
  ),
  HelpTopic(
    id: 'payments-purchases',
    title: 'Payments & Purchases',
    sub: 'Buy coins, transaction history, billing',
    icon: Icons.credit_card,
    sections: [
      HelpSection(
        id: 'buying-coins',
        title: 'Buying Coins',
        articles: [
          HelpArticle(
            id: 'how-to-buy',
            question: 'How do I buy Gold Coins?',
            body: [
              HelpBlock.paragraph('Buying Gold Coins is fast and secure. Our team keeps this guide up to date so you always have the latest steps.'),
              HelpBlock.paragraph('Follow the steps below, and if you still need a hand our Customer Support crew is available 24/7 — just tap **Submit a Request** at the bottom of this page.'),
            ],
          ),
          HelpArticle(
            id: 'payment-methods',
            question: 'What payment methods are accepted?',
            body: [
              HelpBlock.paragraph('We support a range of popular payment methods. Our team keeps this guide up to date so you always have the latest steps.'),
              HelpBlock.paragraph('Follow the steps below, and if you still need a hand our Customer Support crew is available 24/7 — just tap **Submit a Request** at the bottom of this page.'),
            ],
          ),
        ],
      ),
      HelpSection(
        id: 'billing',
        title: 'Billing & History',
        articles: [
          HelpArticle(
            id: 'transaction-history',
            question: 'Where can I see my transaction history?',
            body: [
              HelpBlock.paragraph('Your full transaction history is always available. Our team keeps this guide up to date so you always have the latest steps.'),
              HelpBlock.paragraph('Follow the steps below, and if you still need a hand our Customer Support crew is available 24/7 — just tap **Submit a Request** at the bottom of this page.'),
            ],
          ),
          HelpArticle(
            id: 'failed-payment',
            question: 'My payment failed. What should I do?',
            body: [
              HelpBlock.paragraph('A failed payment is usually easy to resolve. Our team keeps this guide up to date so you always have the latest steps.'),
              HelpBlock.paragraph('Follow the steps below, and if you still need a hand our Customer Support crew is available 24/7 — just tap **Submit a Request** at the bottom of this page.'),
            ],
          ),
        ],
      ),
    ],
  ),
  HelpTopic(
    id: 'prize-redemption',
    title: 'Prize Redemption',
    sub: 'Cashing out Sweep Coins, payout status',
    icon: Icons.emoji_events,
    sections: [
      HelpSection(
        id: 'redeeming',
        title: 'Redeeming Prizes',
        articles: [
          HelpArticle(
            id: 'how-to-redeem',
            question: 'How do I redeem my Sweep Coins?',
            body: [
              HelpBlock.paragraph('Redeeming your Sweep Coins is straightforward. Our team keeps this guide up to date so you always have the latest steps.'),
              HelpBlock.paragraph('Follow the steps below, and if you still need a hand our Customer Support crew is available 24/7 — just tap **Submit a Request** at the bottom of this page.'),
            ],
          ),
          HelpArticle(
            id: 'redemption-requirements',
            question: 'What are the redemption requirements?',
            body: [
              HelpBlock.paragraph('A few requirements apply before you can redeem. Our team keeps this guide up to date so you always have the latest steps.'),
              HelpBlock.paragraph('Follow the steps below, and if you still need a hand our Customer Support crew is available 24/7 — just tap **Submit a Request** at the bottom of this page.'),
            ],
          ),
        ],
      ),
      HelpSection(
        id: 'payout-status',
        title: 'Payout Status',
        articles: [
          HelpArticle(
            id: 'how-long-payout',
            question: 'How long does a payout take?',
            body: [
              HelpBlock.paragraph('Payout times vary by method. Our team keeps this guide up to date so you always have the latest steps.'),
              HelpBlock.paragraph('Follow the steps below, and if you still need a hand our Customer Support crew is available 24/7 — just tap **Submit a Request** at the bottom of this page.'),
            ],
          ),
        ],
      ),
    ],
  ),
  HelpTopic(
    id: 'games-technical',
    title: 'Games & Technical Issues',
    sub: 'Gameplay, loading problems, bugs',
    icon: Icons.sports_esports,
    sections: [
      HelpSection(
        id: 'gameplay',
        title: 'Gameplay',
        articles: [
          HelpArticle(
            id: 'game-not-loading',
            question: 'A game won\'t load. What can I do?',
            body: [
              HelpBlock.paragraph('Most loading issues clear up with a few steps. Our team keeps this guide up to date so you always have the latest steps.'),
              HelpBlock.paragraph('Follow the steps below, and if you still need a hand our Customer Support crew is available 24/7 — just tap **Submit a Request** at the bottom of this page.'),
            ],
          ),
          HelpArticle(
            id: 'game-froze',
            question: 'My game froze mid-round. Are my coins safe?',
            body: [
              HelpBlock.paragraph('Your balance is always protected. Our team keeps this guide up to date so you always have the latest steps.'),
              HelpBlock.paragraph('Follow the steps below, and if you still need a hand our Customer Support crew is available 24/7 — just tap **Submit a Request** at the bottom of this page.'),
            ],
          ),
        ],
      ),
      HelpSection(
        id: 'technical',
        title: 'Technical Issues',
        articles: [
          HelpArticle(
            id: 'clear-cache',
            question: 'How do I clear my cache?',
            body: [
              HelpBlock.paragraph('Clearing your cache resolves many technical issues. Our team keeps this guide up to date so you always have the latest steps.'),
              HelpBlock.paragraph('Follow the steps below, and if you still need a hand our Customer Support crew is available 24/7 — just tap **Submit a Request** at the bottom of this page.'),
            ],
          ),
        ],
      ),
    ],
  ),
  HelpTopic(
    id: 'promotions-bonuses',
    title: 'Promotions & Bonuses',
    sub: 'Daily login, referral rewards, VIP program',
    icon: Icons.card_giftcard,
    sections: [
      HelpSection(
        id: 'daily-bonuses',
        title: 'Daily Bonuses',
        articles: [
          HelpArticle(
            id: 'daily-login',
            question: 'How does the Daily Login bonus work?',
            body: [
              HelpBlock.paragraph('Log in every day to keep your streak going. Our team keeps this guide up to date so you always have the latest steps.'),
              HelpBlock.paragraph('Follow the steps below, and if you still need a hand our Customer Support crew is available 24/7 — just tap **Submit a Request** at the bottom of this page.'),
            ],
          ),
          HelpArticle(
            id: 'claim-bonus',
            question: 'How do I claim a bonus?',
            body: [
              HelpBlock.paragraph('Claiming a bonus takes just one tap. Our team keeps this guide up to date so you always have the latest steps.'),
              HelpBlock.paragraph('Follow the steps below, and if you still need a hand our Customer Support crew is available 24/7 — just tap **Submit a Request** at the bottom of this page.'),
            ],
          ),
        ],
      ),
      HelpSection(
        id: 'referrals',
        title: 'Referrals & VIP',
        articles: [
          HelpArticle(
            id: 'refer-a-friend',
            question: 'How does Refer a Friend work?',
            body: [
              HelpBlock.paragraph('Invite friends and earn rewards together. Our team keeps this guide up to date so you always have the latest steps.'),
              HelpBlock.paragraph('Follow the steps below, and if you still need a hand our Customer Support crew is available 24/7 — just tap **Submit a Request** at the bottom of this page.'),
            ],
          ),
        ],
      ),
    ],
  ),
  HelpTopic(
    id: 'responsible-gaming',
    title: 'Responsible Gaming',
    sub: 'Play limits, self-exclusion, responsible gameplay',
    icon: Icons.verified_user,
    sections: [
      HelpSection(
        id: 'play-limits',
        title: 'Play Limits',
        articles: [
          HelpArticle(
            id: 'set-limits',
            question: 'How do I set purchase limits?',
            body: [
              HelpBlock.paragraph('Purchase limits help you stay in control. Our team keeps this guide up to date so you always have the latest steps.'),
              HelpBlock.paragraph('Follow the steps below, and if you still need a hand our Customer Support crew is available 24/7 — just tap **Submit a Request** at the bottom of this page.'),
            ],
          ),
          HelpArticle(
            id: 'activity-reminders',
            question: 'How do activity reminders work?',
            body: [
              HelpBlock.paragraph('Activity reminders keep your play in check. Our team keeps this guide up to date so you always have the latest steps.'),
              HelpBlock.paragraph('Follow the steps below, and if you still need a hand our Customer Support crew is available 24/7 — just tap **Submit a Request** at the bottom of this page.'),
            ],
          ),
        ],
      ),
      HelpSection(
        id: 'self-exclusion',
        title: 'Self-Exclusion',
        articles: [
          HelpArticle(
            id: 'take-a-break',
            question: 'How do I take a break or self-exclude?',
            body: [
              HelpBlock.paragraph('Taking a break is easy and immediate. Our team keeps this guide up to date so you always have the latest steps.'),
              HelpBlock.paragraph('Follow the steps below, and if you still need a hand our Customer Support crew is available 24/7 — just tap **Submit a Request** at the bottom of this page.'),
            ],
          ),
        ],
      ),
    ],
  ),
];
