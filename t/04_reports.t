use strict;
use Test::More tests => 15;
use Benchmark::Timer;

# Empty trials are far shorter than the clock can time well, so hide the
# warning about that
$SIG{__WARN__} = sub { warn @_ unless $_[0] =~ /^Trials of / };

# ------------------------------------------------------------------------
# Basic tests of the Benchmark::Timer library.

my $t = Benchmark::Timer->new;

my ($report, %reports);

$t->start('tag1');
$t->stop;

#1
ok(1, 'Start/stop a tag');

$report = $t->report;

#2
like($report, qr/^1 trial of tag1 \(.* total\)\n$/,
  'Single timing report');

$t->start('tag1');
$t->stop;

$report = $t->report;

#3
like($report, qr/^2 trials of tag1 \(.* total\), .*\/trial\n$/,
  'Multiple timing report');

$report = $t->reports;

#4
like($report, qr/^2 trials of tag1 \(.* total\), .*\/trial\n$/,
  'Multiple timing report--scalar');

%reports = $t->reports;

#4
is(scalar keys %reports, 1,
  'Multiple timing report--hash');

$t->start('tag2');
$t->stop;

$report = $t->report;

#6
like($report, qr/^1 trial of tag2 \(.* total\)\n$/,
  'Single timing report--last tag used');

$report = $t->reports;

#7
like($report, qr/^2 trials of tag1 \(.* total\), .*\/trial\n1 trial of tag2 \(.* total\)\n$/,
  'Multiple timing report--scalar');

%reports = $t->reports;

#8
is(scalar keys %reports, 2,
  'Multiple timing report--hash');

#9
like($reports{'tag1'}, qr/^2 trials of tag1 \(.* total\), .*\/trial\n$/,
  'Multiple timing report--hash element 1');

#10
like($reports{'tag2'}, qr/^1 trial of tag2 \(.* total\)\n$/,
  'Multiple timing report--hash element 2');

# ------------------------------------------------------------------------
# A tag with no finished trials keeps its place in the list of reports and
# results, so that the tags and values still pair up

{
    my @warnings;
    local $SIG{__WARN__} = sub { push @warnings, shift };

    my $t = Benchmark::Timer->new(skip => 1);
    $t->start('skipped');
    $t->stop('skipped');
    $t->start('done');
    $t->stop('done');
    $t->start('done');
    $t->stop('done');

    my %reports = $t->reports;
    ok(exists $reports{'skipped'} && !defined $reports{'skipped'},
      'Reports of a tag with no finished trials');
    like($reports{'done'}, qr/^1 trial of done /, 'Reports of the next tag');

    my %results = $t->results;
    ok(exists $results{'skipped'} && !defined $results{'skipped'}
         && defined $results{'done'},
      'Results of a tag with no finished trials');

    like(scalar $t->reports, qr/^1 trial of done [^\n]*\n$/,
      'Scalar reports skip a tag with no finished trials');
    is(scalar(grep { /uninitialized/ } @warnings), 0,
      'No uninitialized warnings');
}
