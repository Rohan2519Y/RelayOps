/// All user-facing text, so the app is easy to rebrand.
abstract final class Strings {
  static const appName = 'RelayOps';
  static const tagline =
      'From scattered reports to coordinated real-world action.';

  static const signOut = 'Sign out';
  static const retry = 'Try again';
  static const loading = 'Loading';
  static const cancel = 'Cancel';

  static const workspaces = 'Your workspaces';
  static const noWorkspaces = 'No workspaces yet';
  static const noWorkspacesHint =
      'Create one for your team, or join with an invite code.';
  static const createWorkspace = 'Create workspace';
  static const joinWorkspace = 'Join with code';

  static const workspaceName = 'Workspace name';
  static const workspaceNameError = 'Enter 2 to 60 characters.';
  static const chooseTemplate = 'Choose a template';

  static const inviteCode = 'Invite code';
  static const inviteCodeError = 'The code has 8 characters.';
  static const inviteCodeHint = 'Ask your workspace admin for the code.';
  static const join = 'Join';
  static const stillLoading = 'Still loading. The server may be waking up.';
  static String alreadyMember(String name) => 'You are already in $name.';
  static const alreadyRegistered =
      'This email is already registered. Sign in with your password.';
  static const copyCode = 'Copy code';
  static const about =
      'For teams that keep a building, a site or an event running. Report a '
      'problem, the right person is sent, and you see proof when it is fixed.';
  static const aboutSteps = [
    ('Report', 'Say what happened and add a photo'),
    ('Assign', 'The best responder is picked at once'),
    ('Verify', 'Photo proof, then an admin signs off'),
  ];
  static const demoTitle = 'Try the demo';
  static const demoHint =
      'No sign-up needed. Open a shared workspace with 13 people and 23 reports as';
  static const demoAdmin = 'Admin: Priya';
  static const demoResponder = 'Responder: Ravi';
  static const demoReporter = 'Reporter: Anita';
  static const demoFailed = 'The demo could not be opened. Try again.';
  static const resetDemo = 'Reset demo data';
  static const resetDemoTitle = 'Reset the demo?';
  static const resetDemoBody =
      'All reports are replaced with the starting set, and the demo people '
      'get their roles back. Everyone using the demo sees this.';
  static const resetDemoDone = 'The demo is back to its starting state.';
  static const resetAction = 'Reset';
  static const boardColumns = {
    'triaged': 'To assign',
    'assigned': 'Assigned',
    'inProgress': 'In progress',
    'resolved': 'To verify',
    'verified': 'Verified',
  };
  static const boardAssign = 'Needs assigning';
  static const boardView = 'Board';
  static const listView = 'List';
  static const boardEmpty = 'Nothing here';
  static const boardMore = 'Showing the newest. Use the list for older ones.';
  static const searchHint = 'Search reports';
  static const sortNewest = 'Newest first';
  static const sortOldest = 'Oldest first';
  static const sort = 'Sort';
  static const sendComment = 'Send';
  static const addComment = 'Add a comment';
  static const commentHint = 'Write a short note';
  static const commentFailed = 'The comment was not sent. Try again.';
  static const reopen = 'Reopen';
  static const reopenTitle = 'Reopen this report?';
  static const reopenReason = 'Why is it reopened?';
  static const offlineBanner = 'You are offline. Showing saved data.';
  static const refresh = 'Refresh';
  static const analytics = 'Analytics';
  static const last14Days = 'Last 14 days';
  static const reportedLabel = 'Reported';
  static const resolvedLabel = 'Resolved';
  static const byCategory = 'By category';
  static const byZone = 'By zone';
  static const topResponders = 'Top responders';
  static const noAnalytics = 'Nothing to show yet';
  static const noAnalyticsHint = 'Reports and resolutions will appear here.';
  static const dailyActivity = 'Daily activity';
  static const codeCopied = 'Invite code copied.';
  static const newCode = 'New code';
  static const newCodeTitle = 'Replace the invite code?';
  static const newCodeBody = 'The current code will stop working.';
  static const replace = 'Replace';

  static const reportIssue = 'Report an issue';
  static const allReports = 'All incidents';
  static const myReports = 'Your incidents';
  static const noReports = 'Nothing reported yet';
  static const noReportsHint = 'Reports and their progress appear here.';
  static const loadMore = 'Load more';
  static const whatHappened = 'What happened?';
  static const reportError = 'Describe it in 3 to 1000 characters.';
  static const zone = 'Zone';
  static const zoneError = 'Choose where it is.';
  static const send = 'Send report';
  static const addPhoto = 'Add photo';
  static const removePhoto = 'Remove photo';
  static const takePhoto = 'Take a photo';
  static const fromGallery = 'Choose from gallery';
  static const photo = 'Photo';
  static const photoFailed =
      'The report was sent, but a photo was not. Add it again here.';
  static const photoRejected = 'The photo could not be added.';
  static const incident = 'Incident';
  static const timeline = 'Timeline';
  static const system = 'System';
  static const cancelIncident = 'Cancel incident';
  static const cancelTitle = 'Cancel this incident?';
  static const cancelBody = 'Nobody will be sent to deal with it.';
  static const keep = 'Keep it';

  static const statuses = {
    'reported': 'Reported',
    'triaged': 'Triaged',
    'assigned': 'Assigned',
    'accepted': 'Accepted',
    'inProgress': 'In progress',
    'resolved': 'Resolved',
    'verified': 'Verified',
    'rejected': 'Rejected',
    'cancelled': 'Cancelled',
  };

  static const triageByRules = 'Sorted by triage rules';
  static const triageByAdmin = 'Sorted by an admin';
  static const category = 'Category';
  static const skillsNeeded = 'Skills needed';
  static const anySkill = 'Any';

  static const _keyLabels = {'hvac': 'HVAC', 'av_tech': 'AV tech'};

  /// `crowd_control` reads as "Crowd control".
  static String keyLabel(String key) =>
      _keyLabels[key] ??
      (key.isEmpty
          ? key
          : key[0].toUpperCase() + key.substring(1).replaceAll('_', ' '));

  static String reportedBy(String name) => 'Reported by $name';

  static const live = 'Live';
  static const reconnecting = 'Reconnecting…';

  static const dashboard = 'Dashboard';
  static const tasks = 'Tasks';
  static const reports = 'Reports';
  static const team = 'Team';
  static const profile = 'Profile';

  static const openCount = 'Open';
  static const criticalCount = 'Critical';
  static const unassignedCount = 'Unassigned';
  static const toVerifyCount = 'To verify';
  static const averageAssign = 'Time to assign';
  static const averageResolve = 'Time to resolve';
  static const noValue = '–';
  static const needsAttention = 'Needs attention';
  static const status = 'Status';
  static const priority = 'Priority';
  static const all = 'All';
  static const noMatches = 'No incidents match';

  static const needsAssignment = 'Needs manual assignment';
  static const duplicate = 'Duplicate';
  static const alreadyReported = 'Already reported and being handled.';
  static const unmerge = 'Not a duplicate';
  static const assignee = 'Assigned to';
  static const unassigned = 'Nobody yet';
  static const assign = 'Assign';
  static const reassign = 'Reassign';
  static const chooseResponder = 'Choose a responder';
  static const noResponders = 'No responders yet';
  static const noRespondersHint = 'Promote someone on the Team tab.';
  static const proof = 'Proof of resolution';
  static const addProof = 'Add proof photo';
  static const resolve = 'Resolve';
  static const resolutionNote = 'What was done?';
  static const verify = 'Verify';
  static const reject = 'Reject';
  static const rejectTitle = 'Reject this resolution?';
  static const rejectReason = 'What is still wrong?';
  static const editTriage = 'Correct category or priority';
  static const save = 'Save';

  static const accept = 'Accept';
  static const decline = 'Decline';
  static const declineTitle = 'Decline this task?';
  static const declineReason = 'Reason (optional)';
  static const startWork = 'Start work';
  static const timeUp = 'Time is up';
  static const availability = 'Availability';
  static const myZone = 'Your zone';
  static const noZone = 'No zone';
  static const noTasks = 'No tasks right now';
  static const noTasksHint = 'Set yourself to Available to receive work.';
  static const history = 'Completed';
  static const noHistory = 'Nothing completed yet';
  static const currentTasks = 'Current';

  static const skills = 'Skills';
  static const role = 'Role';
  static const you = 'You';
  static const name = 'Your name';
  static const nameSaved = 'Name saved.';
  static const switchWorkspace = 'Switch workspace';

  static const availabilities = {
    'available': 'Available',
    'busy': 'Busy',
    'offline': 'Offline',
  };

  static String acceptWithin(String time) => 'Accept within $time';
  static String score(double value) => 'Score ${value.round()}';
  static String reportedAgain(int count) =>
      'Reported $count more ${count == 1 ? 'time' : 'times'}';
  static String originalIs(String status) => 'The first report is $status.';
  static String activeTasks(int count) =>
      '$count active ${count == 1 ? 'task' : 'tasks'}';

  static const skip = 'Skip';
  static const next = 'Next';
  static const getStarted = 'Get started';
  static const onboarding = [
    (
      title: 'Report it once',
      body: 'Say what happened, where, and add a photo. It is sorted at once.',
    ),
    (
      title: 'The right person gets it',
      body: 'Skills, zone and workload decide who is asked, with a countdown.',
    ),
    (
      title: 'See it through',
      body: 'Follow every step live, up to photo proof and verification.',
    ),
  ];

  static const serverUnreachable =
      'Cannot reach the server. Check your connection.';
  static const somethingWrong = 'Something went wrong. Please try again.';
  static const signInFailed = 'Sign-in failed. Please try again.';

  static const templates = {
    'facility': (
      name: 'Facility Team',
      description: 'Maintenance, safety and cleaning across a building.',
    ),
    'event': (
      name: 'Event Crew',
      description: 'Medical, security and logistics at a live event.',
    ),
  };

  static const priorities = {
    'low': 'Low',
    'medium': 'Medium',
    'high': 'High',
    'critical': 'Critical',
  };

  static const roles = {
    'admin': 'Admin',
    'responder': 'Responder',
    'reporter': 'Reporter',
  };
}
