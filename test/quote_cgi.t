use strict;
use warnings;
use FindBin;
use Test::More;

# Load the formatter without accepting FastCGI requests or connecting to a database.
local $INC{"CGI/Fast.pm"} = __FILE__;
local $INC{"DBI.pm"} = __FILE__;
sub CGI::Fast::new { return }

do "$FindBin::Bin/../public/fcgi-bin/quote.cgi";
die $@ if $@;
die $! if $!;

my @fields = ("one\ntwo\r\nthree\rfour\x0bfive", "first\n\nlast", q{It's ("quoted")}, "two  spaces", undef);
convert_special_chars(\@fields);

is $fields[0], "one two three four five", "LF, CRLF, CR and vertical tab separate words";
is $fields[1], "first last", "consecutive line breaks produce one space";
is $fields[2], "It&#39;s &#40;&#34;quoted&#34;&#41;", "quotes and parentheses remain escaped";
is $fields[3], "two  spaces", "ordinary spaces are preserved";
is $fields[4], undef, "missing fields are left alone";

done_testing;
