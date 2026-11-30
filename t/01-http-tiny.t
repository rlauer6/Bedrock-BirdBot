#!/usr/bin/env perl

use strict;
use warnings;

use Test::More;
use Bedrock::BirdBot;

{
  package Local::BirdBot::UA;

  sub new {
    my ( $class, $response ) = @_;
    return bless { response => $response }, $class;
  }

  sub get {
    my ( $self, $url ) = @_;
    $self->{last_url} = $url;
    return $self->{response};
  }
}

{
  package Local::BirdBot;

  our @ISA = ('Bedrock::BirdBot');

  sub new {
    my ( $class, $ua ) = @_;
    return bless { ua => $ua }, $class;
  }

  sub get_ua {
    my ($self) = @_;
    return $self->{ua};
  }

  sub save_image {
    my ( $self, $filename, $bytes ) = @_;
    $self->{saved} = [ $filename, $bytes ];
    return;
  }
}

my $ua  = Local::BirdBot::UA->new( { success => 1, content => "\x00\xff\x89PNG" } );
my $bot = Local::BirdBot->new($ua);

ok( $bot->fetch_image( 'https://example.test/image.png', 'bird.png' ), 'successful image download' );
is_deeply( $bot->{saved}, [ 'bird.png', "\x00\xff\x89PNG" ], 'image bytes preserved without decoding' );

$ua->{response} = { success => 0, status => 404, content => 'Not found' };
ok( !$bot->fetch_image( 'https://example.test/missing.png', 'missing.png' ), 'failed image download rejected' );

$ua->{response} = { success => 1, content => '{"query":{"search":[]}}' };
my $search = $bot->find_bird('Northern Cardinal');
ok( $search->{success}, 'search returns HTTP::Tiny response' );
like( $ua->{last_url}, qr/srsearch=intitle%3ANorthern%20Cardinal/, 'multiword search is URL encoded' );

$ua->{response} = { success => 1, content => '{"query":{"pages":{"42":{"imageinfo":[{"url":"https://example.test/bird.jpg"}]}}}}' };
is( $bot->get_image_url( 'File:Bird.jpg', 'Bird' ), 'https://example.test/bird.jpg', 'imageinfo JSON response decoded' );

$ua->{response} = { success => 0, status => 503, content => 'Unavailable' };
ok( !defined $bot->get_image_url( 'File:Bird.jpg', 'Bird' ), 'failed imageinfo request rejected' );

done_testing;
