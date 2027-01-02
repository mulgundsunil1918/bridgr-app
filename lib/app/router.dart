import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../cloud/live.dart';
import '../design/kit.dart';
import '../domain/store.dart';
import '../family/book.dart';
import '../family/booking.dart';
import '../family/care.dart';
import '../family/cycle.dart';
import '../family/diary.dart';
import '../family/journey.dart';
import '../family/extras.dart';
import '../family/feeding.dart';
import '../family/fertility.dart';
import '../family/keeps.dart';
import '../family/learn.dart';
import '../family/memory.dart';
import '../family/alerts.dart';
import '../family/chat.dart';
import '../family/more.dart';
import '../family/people.dart';
import '../family/prices.dart';
import '../family/records.dart';
import '../family/remind.dart';
import '../family/search.dart';
import '../family/shared.dart';
import '../family/shop.dart';
import '../family/today.dart';
import '../family/tools.dart';
import '../family/tracking.dart';
import '../family/vaccine.dart';
import '../family/visits.dart';
import '../ops/appointments.dart';
import '../ops/crew.dart';
import '../ops/home.dart';
import '../ops/onboard.dart';
import '../ops/parts.dart';
import '../ops/payments.dart';
import '../ops/support.dart';
import '../practice/calendar.dart';
import '../practice/money.dart';
import '../practice/papers.dart';
import '../practice/patients.dart';
import '../practice/practice.dart';
import '../practice/sales.dart';
import '../practice/visit.dart';
import '../practice/workday.dart';
import 'account.dart';
import 'privacy.dart';
import 'settings.dart';
import 'shell.dart';
import 'start.dart';
import 'welcome.dart';

GoRouter buildRouter(Store store, String? at) {
  GoRoute page(String path, Widget Function(GoRouterState) f) => GoRoute(
    path: path,
    builder: (_, s) =>
        KeyedSubtree(key: ValueKey(s.uri.toString()), child: f(s)),
  );
  GoRoute tab(String path, Widget Function(GoRouterState) f) => GoRoute(
    path: path,
    pageBuilder: (_, s) => NoTransitionPage(child: f(s)),
  );
  Widget mine(GoRouterState s, Widget w) =>
      mayOpen(store, s.uri.path) ? w : const NotYours();
  GoRoute desk(String path, Widget Function(GoRouterState) f) =>
      tab(path, (s) => mine(s, f(s)));
  GoRoute one(String path, Widget Function(String) f) =>
      page(path, (s) => mine(s, f(s.pathParameters['id']!)));
  String id(GoRouterState s) => s.pathParameters['id']!;
  String? q(GoRouterState s, String k) => s.uri.queryParameters[k];

  return GoRouter(
    initialLocation: at ?? '/',
    refreshListenable: store,
    redirect: (_, s) {
      final p = s.uri.path;
      final needed = switch (p.split('/').elementAtOrNull(1)) {
        'f' => Role.family,
        'p' => Role.provider,
        'o' => Role.ops,
        _ => null,
      };
      if (needed == null || store.role == needed) return null;
      if (store is LiveStore && store.role == Role.none && store.autoOpen) {
        store.wanted = s.uri.toString();
      }
      return '/';
    },
    errorBuilder: (context, _) => Screen(
      title: 'This page does not exist',
      children: [
        Blank(
          'Nothing here',
          'The link may be old or mistyped.',
          action: 'Go to the start',
          onAction: () => context.go('/'),
        ),
      ],
    ),
    routes: [
      page('/', (_) => store.live ? const Home() : const Welcome()),
      if (store.live)
        page(
          '/account',
          (s) => AccountPage(isNew: q(s, 'new') != null, next: q(s, 'for')),
        ),
      page('/privacy', (_) => const PolicyPage(Policy.privacy)),
      page('/terms', (_) => const PolicyPage(Policy.terms)),
      page('/about', (_) => const AboutPage()),
      page('/start/family', (s) => StartFamily(first: q(s, 'for'))),
      page('/start/provider', (_) => const StartProvider()),
      ShellRoute(
        builder: (_, s, child) => Shell(path: s.uri.path, child: child),
        routes: [
          // Family
          tab('/f/today', (_) => const TodayPage()),
          page('/f/journey', (_) => const JourneyPage()),
          tab('/f/care', (_) => const CarePage()),
          tab('/f/tools', (_) => const TrackPage()),
          page('/f/shop', (_) => const ShopPage()),
          tab('/f/family', (_) => const FamilyPage()),
          page(
            '/f/find',
            (s) => FindPage(
              need: q(s, 'need'),
              text: q(s, 'q') ?? '',
              plan: q(s, 'plan'),
              about: q(s, 'about'),
            ),
          ),
          page(
            '/f/provider/:id',
            (s) => ProviderPage(
              id(s),
              plan: q(s, 'plan'),
              about: q(s, 'about'),
              need: q(s, 'need'),
            ),
          ),
          page(
            '/f/book/:id',
            (s) => BookPage(
              id(s),
              service: q(s, 'service'),
              plan: q(s, 'plan'),
              about: q(s, 'about'),
              need: q(s, 'need'),
            ),
          ),
          page('/f/bookings', (_) => const BookingsPage()),
          page('/f/booking/:id', (s) => BookingPage(id(s))),
          page('/f/week/:id', (s) => WeekPage(int.tryParse(id(s)) ?? 8)),
          GoRoute(path: '/f/profiles', redirect: (_, _) => '/f/family'),
          page('/f/arrived', (_) => const ArrivedPage()),
          page('/f/member/:id', (s) => MemberPage(id(s))),
          page('/f/add', (s) => AddMemberPage(who: q(s, 'who') ?? 'child')),
          tab('/f/records', (_) => const RecordsPage()),
          page('/f/record/:id', (s) => RecordPage(id(s))),
          page('/f/summary/:id', (s) => SummaryPage(id(s))),
          page('/f/sharing', (_) => const SharingPage()),
          page('/f/vaccines/:id', (s) => VaccinesPage(id(s))),
          page('/f/growth/:id', (s) => GrowthPage(id(s))),
          page('/f/milestones/:id', (s) => MilestonesPage(id(s))),
          page('/f/diary/:id', (s) => DiaryPage(id(s))),
          page('/f/health', (_) => const HealthPage()),
          page('/f/period', (_) => const PeriodPage()),
          page(
            '/f/calc/:id',
            (s) => switch (id(s)) {
              'due' => const DueCalc(),
              'vaccines' => const VaccineCalc(),
              'fever' => const FeverCalc(),
              'growth' => const GrowthCalc(),
              'fertile' => const FertileCalc(),
              'weight' => const GainCalc(),
              'early' => const EarlyCalc(),
              'height' => const HeightCalc(),
              _ => const Missing(home: '/f/tools'),
            },
          ),
          page('/f/mood', (_) => const MoodPage()),
          page('/f/contractions', (_) => const ContractionsPage()),
          page('/f/reminders', (_) => const RemindersPage()),
          page('/f/reminders/:id', (s) => PersonNudges(id(s))),
          page('/f/product/:id', (s) => ProductPage(id(s))),
          page('/f/cart', (_) => const CartPage()),
          page('/f/orders', (_) => const OrdersPage()),
          page('/f/order/:id', (s) => OrderPage(id(s))),
          page('/f/help', (_) => const HelpPage()),
          page('/f/search', (_) => const SearchPage()),
          tab('/f/learn', (_) => const LearnPage()),
          page('/f/vaccine', (_) => const VaccineListPage()),
          page('/f/prices', (s) => PricesPage(who: q(s, 'm'))),
          page('/f/vaccine/:id', (s) => VaccinePage(id(s))),
          page('/f/learn/:id', (s) => LessonPage(id(s))),
          page('/f/topic/:id', (s) => TopicPage(id(s))),
          page('/f/visits/:id', (st) => VisitsPage(st.pathParameters['id']!)),
          page('/f/fertility', (_) => const FertilityPage()),
          page('/f/semen', (_) => const SemenPage()),
          page('/f/myths', (_) => const MythsPage()),
          page('/f/credits', (_) => const CreditsPage()),
          page('/f/answers', (_) => const AnswersPage()),
          page('/f/ask', (_) => const AskPage()),
          page('/f/bag', (_) => const BagPage()),
          page('/f/wishes', (_) => const WishesPage()),
          page('/f/helpers', (_) => const HelpersPage()),
          page('/f/memorybook/:id', (s) => MemoryBookPage(id(s))),
          page('/f/memories/:id', (s) => MemoryPage(id(s))),
          page('/f/firsts/:id', (s) => MemoryPage(id(s))),
          page('/f/teeth/:id', (s) => TeethPage(id(s))),
          page('/f/breathe', (_) => const BreathePage()),
          page('/f/letters/:id', (s) => MemoryPage(id(s))),
          page('/f/names', (_) => const NamesPage()),
          page('/f/foods/:id', (s) => FoodsPage(id(s))),
          page('/f/meals/:id', (s) => MealsPage(id(s))),
          page('/f/recipes', (s) => RecipesPage(who: q(s, 'm'))),
          page('/f/dish/:id', (s) => DishPage(id(s))),
          page('/f/medicines/:id', (s) => MedicinesPage(id(s))),
          page('/f/body', (_) => const BodyPage()),
          page('/f/money', (_) => const MoneyPage()),
          page('/f/messages', (_) => const MessagesPage()),
          page('/f/chat/:id', (s) => ChatPage(id(s))),
          page('/f/alerts', (_) => const AlertsPage()),
          page('/f/settings', (_) => const SettingsPage()),
          page('/f/settings/:id', (s) => SettingsPart(id(s))),
          page('/f/support', (s) => SupportPage(topic: q(s, 'topic'))),
          page('/f/question/:id', (s) => MyQuestionPage(id(s))),
          page('/f/contact', (_) => const ContactPage()),
          page('/f/blocked', (_) => const BlockedPage()),
          // Provider
          tab('/p/today', (_) => const WorkdayPage()),
          tab('/p/calendar', (_) => const CalendarPage()),
          tab('/p/patients', (_) => const PatientsPage()),
          tab('/p/products', (_) => const ProductsPage()),
          tab('/p/earnings', (_) => const EarningsPage()),
          tab('/p/practice', (_) => const PracticePage()),
          page('/p/booking/:id', (s) => VisitPage(id(s))),
          page('/p/patient/:id', (s) => PatientPage(id(s))),
          page('/p/order/:id', (s) => SellerOrderPage(id(s))),
          page('/p/services', (_) => const ServicesPage()),
          page('/p/hours', (_) => const HoursPage()),
          page('/p/profile', (_) => const ProfilePage()),
          page('/p/reviews', (_) => const ReviewsPage()),
          page('/p/team', (_) => const TeamPage()),
          page('/p/messages', (_) => const MessagesPage()),
          page('/p/chat/:id', (s) => ChatPage(id(s))),
          page('/p/alerts', (_) => const AlertsPage()),
          page('/p/settings', (_) => const SettingsPage()),
          page('/p/settings/:id', (s) => SettingsPart(id(s))),
          page('/p/support', (s) => SupportPage(topic: q(s, 'topic'))),
          page('/p/question/:id', (s) => MyQuestionPage(id(s))),
          page('/p/blocked', (_) => const BlockedPage()),
          page('/p/bill/:id', (s) => BillPage(id(s))),
          page('/p/papers', (_) => const PapersPage()),
          // Bridgr team
          desk('/o/overview', (_) => const OverviewPage()),
          desk('/o/work', (_) => const WorkPage()),
          desk('/o/onboard', (s) => OnboardPage(at: q(s, 'part'))),
          desk('/o/bookings', (_) => const AllBookingsPage()),
          desk('/o/money', (s) => PaymentsPage(bills: q(s, 'tab') == 'bills')),
          desk('/o/orders', (_) => const AllOrdersPage()),
          desk('/o/families', (_) => const FamiliesPage()),
          desk('/o/support', (_) => const QuestionsPage()),
          desk('/o/safety', (_) => const SafetyPage()),
          desk('/o/supply', (_) => const SupplyPage()),
          desk('/o/rates', (_) => const RatesPage()),
          desk('/o/notices', (_) => const NoticesPage()),
          desk('/o/app', (_) => const AppPage()),
          desk('/o/team', (_) => const CrewPage()),
          desk('/o/log', (_) => const LogPage()),
          desk('/o/me', (_) => const SettingsPage()),
          one('/o/me/:id', SettingsPart.new),
          desk('/o/more', (_) => const MorePage()),
          one('/o/task/:id', TaskPage.new),
          one('/o/lead/:id', LeadPage.new),
          one('/o/provider/:id', ProviderDeskPage.new),
          one('/o/booking/:id', BookingDeskPage.new),
          one('/o/bill/:id', BillDeskPage.new),
          one('/o/order/:id', OrderDeskPage.new),
          one('/o/family/:id', FamilyDeskPage.new),
          one('/o/ticket/:id', QuestionPage.new),
          one('/o/report/:id', ReportPage.new),
          one('/o/staff/:id', StaffPage.new),
          one('/o/squad/:id', SquadPage.new),
          page('/o/alerts', (_) => const AlertsPage()),
        ],
      ),
    ],
  );
}
