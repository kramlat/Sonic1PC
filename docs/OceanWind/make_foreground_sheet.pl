#!/usr/bin/perl
use strict; use warnings;
# Ocean Wind foreground chunk sheet: 16 columns x 6 rows of 128x128 chunks (room for 256 chunks: 16 x 16). Genesis-quantised colours, transparent background.
my ($COLS,$ROWS)=(16,6); my ($W,$H)=($COLS*128,$ROWS*128);
my @px=((0)x($W*$H));
sub rgb{ 0x1000000|($_[0]<<16)|($_[1]<<8)|$_[2] }
my %c=(
 outline=>rgb(109,73,36), sandL=>rgb(255,255,182), sandM=>rgb(255,219,146), sandS=>rgb(219,182,109), sandK=>rgb(182,146,73),
 woodL=>rgb(255,182,73), woodM=>rgb(219,146,36), woodD=>rgb(146,73,0), woodO=>rgb(73,36,0), frost=>rgb(255,255,255), rail=>rgb(255,219,109),
 leaf=>rgb(0,182,36), leafD=>rgb(0,109,36), trunk=>rgb(219,146,73), trunkD=>rgb(146,73,36),
 rockL=>rgb(255,219,182),rockM=>rgb(219,182,146),rockD=>rgb(146,109,73),rockO=>rgb(73,36,36),grass=>rgb(73,182,0),grassD=>rgb(0,109,0),
 red=>rgb(255,73,73),redD=>rgb(182,36,36),redH=>rgb(255,146,146),
 woodH=>rgb(255,219,109), woodS=>rgb(182,109,36), blue=>rgb(36,109,255),blueD=>rgb(0,73,182),blueH=>rgb(109,182,255), cream=>rgb(255,255,219), creamD=>rgb(219,219,182), shade=>rgb(219,182,109), shade2=>rgb(182,146,73),
);
# a piece is drawn in a window: origin (OX,OY), size (PW,PH); drawing outside it is clipped
my ($OX,$OY,$PW,$PH)=(0,0,128,128);
sub win{ ($OX,$OY,$PW,$PH)=($_[0]*128,$_[1]*128,($_[2]//1)*128,($_[3]//1)*128); }
sub put{ my($x,$y,$col)=@_; $x=int($x); $y=int($y); return if $x<0||$y<0||$x>=$PW||$y>=$PH; $px[($OY+$y)*$W+$OX+$x]=$col; }
sub rect{ my($x0,$y0,$x1,$y1,$col)=@_; for my $y($y0..$y1){ for my $x($x0..$x1){ put($x,$y,$col);} } }
sub sandpx{ my($x,$y,$d)=@_; return $c{outline} if $d<2; return $c{sandL} if $d<6; my $col=$c{sandM}; $col=$c{sandS} if (($x*7+$y*13)%11)==0; $col=$c{sandK} if (($x*5+$y*3)%29)==0; $col }
sub sand{ my($h,$x0,$x1)=@_; $x0//=0; $x1//=$PW-1; for my $x($x0..$x1){ my $t=int($h->($x)); $t=0 if $t<0; for my $y($t..$PH-1){ put($x,$y,sandpx($x,$y,$y-$t)); } } }
sub flat{ my $v=shift; sub{ $v } }
my ($L,$Hh)=(96,32);
sub solid{ for my $y(0..$PH-1){for my $x(0..$PW-1){ my $col=$c{sandM}; $col=$c{sandS} if (($x*7+$y*13)%11)==0; $col=$c{sandK} if (($x*5+$y*3)%29)==0; put($x,$y,$col);}} }
# ---- wood parts ----

# one shaded wood column/row tone by position f in 0..1 across the thickness (light on top/left, dark below/right), with a little grain
sub woodtone{ my($f,$x,$y)=@_; my $col= $f<0.10?$c{woodH}: $f<0.30?$c{woodL}: $f<0.58?$c{woodM}: $f<0.80?$c{woodS}: $c{woodD}; $col=$c{woodS} if $col==$c{woodM} && (($x*3+$y*7)%19)==0; $col=$c{woodL} if $col==$c{woodS} && 0; $col }
sub castshadow{ my($x0,$x1,$y,$rows)=@_; $rows//=4; for my $r(0..$rows-1){ for my $x($x0..$x1){ put($x,$y+$r,(($x+$r)%2)?$c{shade2}:$c{shade}) if (($x+$r)%2==0 || $r<$rows-1); } } }
sub plank_deck{ my($x0,$x1,$y)=@_; rect($x0,$y,$x1,$y+1,$c{frost}); rect($x0,$y+1,$x1,$y+1,$c{woodH});
 for my $x($x0..$x1){ my $pl=int(($x+0)/16); for my $d(2..13){ my $f=($d-2)/11; my $col=woodtone($f,$x,$y+$d); $col=$c{woodL} if ($pl%2)==1 && $col==$c{woodM}; put($x,$y+$d,$col); } }
 for(my $x=$x0+(16-$x0%16)%16;$x<=$x1;$x+=16){ rect($x,$y+2,$x,$y+13,$c{woodO}); rect($x+1,$y+2,$x+1,$y+13,$c{woodH}); }
 for(my $x=$x0+6;$x<=$x1;$x+=16){ put($x,$y+8,$c{woodD}); put($x+1,$y+8,$c{woodD}); }
 rect($x0,$y+14,$x1,$y+14,$c{woodD}); rect($x0,$y+15,$x1,$y+15,$c{woodO}); rect($x0,$y+16,$x1,$y+17,$c{woodS}) if 0; }
sub rail{ my($x0,$x1,$ytop,$ybot)=@_; rect($x0,$ytop+2,$x1,$ytop+2,$c{woodH}); rect($x0,$ytop+3,$x1,$ytop+3,$c{rail}); rect($x0,$ytop+4,$x1,$ytop+4,$c{woodS}); rect($x0,$ytop+5,$x1,$ytop+5,$c{woodD});
 rect($x0,$ybot-7,$x1,$ybot-7,$c{woodH}); rect($x0,$ybot-6,$x1,$ybot-6,$c{rail}); rect($x0,$ybot-5,$x1,$ybot-5,$c{woodS}); rect($x0,$ybot-4,$x1,$ybot-4,$c{woodD});
 for(my $x=$x0;$x<=$x1;$x+=32){ for my $xx($x..$x+3){ for my $y($ytop..$ybot-1){ put($xx,$y,woodtone(($xx-$x)/3.5,$xx,$y)); } } rect($x,$ytop,$x+3,$ytop,$c{woodO}); rect($x+4,$ytop+1,$x+4,$ybot-1,$c{woodO}) if 0; } }
sub post{ my($x,$y0,$y1)=@_; for my $xx($x..$x+11){ my $f=($xx-$x)/11.5; for my $y($y0..$y1){ put($xx,$y,woodtone($f*0.95+0.04,$xx,$y)); } put($xx,$y0,$c{woodH}); }
 rect($x,$y0,$x,$y1,$c{woodO}) if 0; rect($x+11,$y0,$x+11,$y1,$c{woodO});
 for(my $y=$y0+8;$y<=$y1;$y+=24){ rect($x,$y,$x+11,$y,$c{woodD}); rect($x,$y+1,$x+11,$y+2,$c{woodS}); rect($x+1,$y+1,$x+4,$y+1,$c{woodH}); } }
# a sloped plank run: top(x) gives the deck's top y; draws deck, rail and (optionally) rail posts every 32
sub sloped_deck{ my($f,$x0,$x1,$rails)=@_; for my $x($x0..$x1){ my $t=int($f->($x)); put($x,$t,$c{frost}); put($x,$t+1,$c{woodH}); for my $d(2..13){ put($x,$t+$d,woodtone(($d-2)/11,$x,$t+$d)); } put($x,$t+14,$c{woodD}); put($x,$t+15,$c{woodO});
   if(($x%16)==0){ for my $d(2..13){ put($x,$t+$d,$c{woodO}); } }
   if($rails){ put($x,$t-18,$c{woodH}); put($x,$t-17,$c{rail}); put($x,$t-16,$c{woodS}); put($x,$t-15,$c{woodD}); } }
 if($rails){ for(my $x=$x0;$x<=$x1;$x+=32){ my $t=int($f->($x+1)); for my $xx($x..$x+3){ for my $y($t-22..$t-1){ put($xx,$y,woodtone(($xx-$x)/3.5,$xx,$y)); } } rect($x,$t-22,$x+3,$t-22,$c{woodO}); } } }
sub rock{ my($x,$y)=@_; my $col=$c{rockM}; $col=$c{rockL} if (($x+int($y/12)*5)%17)<3; $col=$c{rockD} if (($y%24)==0)||(($x*3+$y)%41)==0; put($x,$y,$col); }
# ================= row 0: sand terrain =================
win(1,0); solid();                                   # 1 solid
win(2,0); sand(flat($L));                            # 2 flat low
win(3,0); sand(flat($Hh));                           # 3 flat high
win(4,0); sand(sub{ $L-($L-$Hh)*$_[0]/127 });        # 4 gentle up
win(5,0); sand(sub{ $Hh+($L-$Hh)*$_[0]/127 });       # 5 gentle down
my $ramp=sub{ my $x=shift; $x<32?$L:($x>=96?$Hh:$L-($x-32)) };
win(6,0); sand($ramp); win(7,0); sand(sub{ $ramp->(127-$_[0]) });   # 6,7 45 degree sand ramps
win(8,0); sand(sub{ $L-32*sin(3.14159265*$_[0]/127) });             # 8 hump
win(9,0); sand(sub{ $L-9*abs(sin(3.14159265*$_[0]/32)) });          # 9 bumps (4 small)
win(10,0); sand(sub{ $L-18*sin(3.14159265*$_[0]/127) + 0 }); # 10 low hump (18 high)
win(11,0); sand(sub{ $_[0]<64?$Hh:$L }); for my $y($Hh..$L){ put(64,$y,$c{outline}); put(65,$y,$c{outline}) if $y>$Hh+1; } # 11 step
# 12/13 steep rounded sand bank (96 -> 0, quarter circle-ish: surface y = 96 - 96*(1-sqrt(1-(x/127)^2)) rising to vertical top)
sub sm{ my $u=shift; 3*$u*$u-2*$u*$u*$u }
win(12,0); sand(sub{ $L-96*sm($_[0]/127) });   # steep S-curve bank up (96 rise)
win(13,0); sand(sub{ $L-96*sm((127-$_[0])/127) });
win(14,0); sand(sub{ $_[0]<40?$L:$L+int(($_[0]-40)*0.36) }); for my $x(60..127){ my $t=$L+int(($x-40)*0.36); for my $y($t+3..$t+4){ put($x,$y,$c{frost}) if (($x+$y)%3)!=0; } } # 14 shoreline
win(15,0); sand(flat(64));                                           # 15 flat mid
# ================= row 1: 2-wide hills, props, cliffs, piers =================
# 0-1 big hill (256 wide): up from 96 to 24 and down
win(0,1,2); sand(sub{ $L-72*sin(3.14159265*$_[0]/255) });
# 2-3 long gentle slope up (256 wide, 96 -> 32), 4-5 down
win(2,1,2); sand(sub{ $L-($L-$Hh)*$_[0]/255 });
win(4,1,2); sand(sub{ $Hh+($L-$Hh)*$_[0]/255 });
# parasol drawing: sub(cx_pole, top_y, a, b) panels of two colours, shaded (light left, dark right, rib lines, shadow under the canopy and on the sand)
sub parasol{ my($px,$ty,$hw,$col1,$col1D,$col1H,$col2,$col2D,$col2H,$base)=@_;
 for my $y($ty..$ty+80){ my $tone=$y<$ty+82?1:0; } # pole
 for my $y($ty+14..$base){ put($px-1,$y,$c{woodL}); put($px,$y,$c{woodM}); put($px+1,$y,$c{woodD}); }
 for my $x($px-$hw..$px+$hw){ my $dx=($x-$px)/$hw; my $q=$dx*$dx; $q=1 if $q>1; my $t=$ty+int(22-sqrt(1-$q)*22); my $panel=int(($x-($px-$hw))/($hw*2/7.0))%2;
   my ($m,$d,$h)=$panel?($col2,$col2D,$col2H):($col1,$col1D,$col1H);
   for my $y($t..$ty+22){ my $dep=($y-$t)/22.0; my $col=$m; $col=$h if $dep<0.22 && $dx<0.2; $col=$d if $dx>0.35 || $dep>0.8; $col=$d if $dep>0.55 && $dx>0.1; put($x,$y,$col); }
   put($x,$ty+22,$c{woodO}); put($x,$ty+23,$c{shade2}) if (($x)%2)==0; }
 for my $k(0..7){ my $x=int($px-$hw+$k*$hw*2/7.0); my $dx=($x-$px)/$hw; my $q=$dx*$dx; $q=1 if $q>1; my $t=$ty+int(22-sqrt(1-$q)*22); for my $y($t..$ty+22){ put($x,$y,$c{woodS}) if $k>0&&$k<7; } }
 rect($px-2,$ty-3,$px+2,$ty+1,$c{woodL}); put($px,$ty-4,$c{woodO});
 # shadow of the canopy on the sand
 castshadow($px-$hw+6,$px+$hw+14,$base,3); }
win(6,1); sand(flat($L)); parasol(63,14,38,$c{red},$c{redD},$c{redH},$c{frost},$c{creamD},$c{frost},$L);
# 7 palm, 8 palm mirrored
sub palm{ sand(flat($L)); for my $i(0..70){ my $y=$L-$i; my $x=int(56+(($i*$i)/260.0)); rect($x,$y,$x+5,$y,$c{trunk}); put($x,$y,$c{trunkD}); put($x+5,$y,$c{trunkD}); if($i%6==0){ put($x+1,$y,$c{trunkD}); put($x+2,$y,$c{trunkD}); } }
 my $tx=56+int(70*70/260.0)+3; my $ty=$L-70;
 for my $a([-1,-0.2],[-0.8,-0.9],[0,-1],[0.8,-0.9],[1,-0.2],[-0.6,0.5],[0.6,0.5]){ for my $t(0..26){ my $x=$tx+int($a->[0]*$t*1.4); my $y=$ty+int($a->[1]*$t*0.9+($t*$t)/36.0); rect($x-1,$y-1,$x+1,$y+1,$c{leaf}); put($x,$y+2,$c{leafD}); put($x-1,$y+2,$c{leafD}); } }
 rect($tx-2,$ty-2,$tx+2,$ty+2,$c{trunkD}); }
win(7,1); palm();
{ win(8,1); for my $y(0..127){ for my $x(0..127){ $px[(128+$y)*$W+8*128+$x]=$px[(128+$y)*$W+7*128+127-$x]; } } }
# 9 cliff face, 10 cliff top
win(9,1); for my $y(0..127){ for my $x(0..95){ rock($x,$y); } put(96,$y,$c{rockO}); put(97,$y,$c{rockD}); }
win(10,1); for my $x(0..127){ my $t=$x<80?32:32+int(($x-80)*1.3); for my $y($t..127){ my $d=$y-$t; if($d<3){ put($x,$y,$c{grass}); } elsif($d<6){ put($x,$y,($x%4)<2?$c{grassD}:$c{grass}); } elsif($x<80){ rock($x,$y); } else { put($x,$y,sandpx($x,$y,99)); } } }
# 11 X-braced pillars, 12 high deck, 13-15 pier mid/left/right
win(11,1); post(10,0,127); post(106,0,127); for my $i(0..87){ my $y=8+int($i*120/88); my $xa=22+int($i*84/88); for my $t(0..3){ put($xa+$t-2,$y,$c{woodM}); put(128-$xa-$t+1,$y,$c{woodM}); } put($xa-2,$y,$c{woodL}); put(128-$xa+1,$y,$c{woodL}); put($xa+1,$y,$c{woodO}); put(128-$xa-2,$y,$c{woodO}); }
win(12,1); plank_deck(0,127,16); post(10,32,127); post(106,32,127);
win(13,1); sand(flat($L)); post(10,64,$L+8); post(106,64,$L+8); rail(0,127,28,48); plank_deck(0,127,48); castshadow(4,127,$L,4);
win(14,1); sand(flat($L)); post(22,64,$L+8); post(106,64,$L+8); rail(16,127,28,48); plank_deck(16,127,48); castshadow(20,127,$L,4); rect(16,28,19,47,$c{woodM});
win(15,1); sand(flat($L)); post(10,64,$L+8); post(94,64,$L+8); rail(0,111,28,48); plank_deck(0,111,48); castshadow(0,115,$L,4); rect(108,28,111,47,$c{woodM});
# ================= row 2: wooden ramps =================
# 0/1 gentle plank bridge up/down (rise 64)
win(0,2); { my $f=sub{ 104-64*$_[0]/127 }; sloped_deck($f,0,127,1); post(15,int($f->(20))+16,127); post(95,int($f->(100))+16,127); }
win(1,2); { my $f=sub{ 40+64*$_[0]/127 }; sloped_deck($f,0,127,1); post(22,int($f->(27))+16,127); post(102,int($f->(107))+16,127); }
# 2/3 steep wooden ramp 45 degrees (flat 32, 64 at 45, flat 32) with rails and braced legs
my $wr=sub{ my $x=shift; $x<32?96:($x>=96?32:96-($x-32)) };
win(2,2); sloped_deck($wr,0,127,1); post(4,112,127); post(60,int($wr->(60))+16,127); post(112,int($wr->(112))+16,127);
win(3,2); sloped_deck(sub{ $wr->(127-$_[0]) },0,127,1); post(112,112,127); post(56,int($wr->(71))+16,127); post(4,int($wr->(15))+16,127);
# 4/5 kicker: wooden quarter curve rising and ending in the air (launch)
win(4,2); { my $f=sub{ my $x=$_[0]; my $u=$x/127; 104-72*$u*$u }; sloped_deck($f,0,127,0); post(8,112,127); post(60,int($f->(60))+16,127); post(100,int($f->(100))+16,127); }
win(5,2); { my $f=sub{ my $u=(127-$_[0])/127; 104-72*$u*$u }; sloped_deck($f,0,127,0); post(108,112,127); post(56,int($f->(60))+16,127); post(16,int($f->(20))+16,127); }
# 6/7 wooden hill: gentle bump deck (a plank bridge that humps over 24)
win(6,2); { my $f=sub{ 96-24*sin(3.14159265*$_[0]/127) }; sloped_deck($f,0,127,0); post(12,112,127); post(58,int($f->(64))+16,127); post(104,112,127); }
# 8 wooden flat plank floor with braces (for the underside of a loop approach)
win(8,2); plank_deck(0,127,80); post(10,96,127); post(106,96,127);
# beach equipment (row 2, columns 9 to 15)
# 9 striped lounger
win(9,2); sand(flat($L));
{ for my $x(24..104){ my $t=$L-14; for my $y($t..$t+8){ my $stripe=int(($x-24)/8)%2; my $dep=($y-$t)/8; my $col=$stripe?$c{frost}:$c{blue}; $col=$stripe?$c{creamD}:$c{blueD} if $dep>0.6; $col=$stripe?$c{frost}:$c{blueH} if $dep<0.2; put($x,$y,$col);} put($x,$L-15,$c{woodO}); put($x,$L-5,$c{woodO}); }
  for my $i(0..28){ my $x=24+$i; my $y=$L-14-$i; for my $t(0..8){ my $stripe=int($t/4)%2; put($x-$t*0+0,$y-0,$c{blue}) if 0; } }
  for my $i(0..26){ my $x=20+int($i*0.55); my $y=$L-15-$i; rect($x,$y,$x+7,$y,$i%8<4?$c{blue}:$c{frost}); rect($x,$y+1,$x+7,$y+1,$i%8<4?$c{blueD}:$c{creamD}); }
  rect(26,$L-6,29,$L,$c{woodS}); rect(98,$L-6,101,$L,$c{woodS}); rect(26,$L-6,26,$L,$c{woodH}); rect(98,$L-6,98,$L,$c{woodH}); castshadow(22,110,$L,3); }
# 10 two surfboards stuck in the sand (one red, one blue, shaded)
win(10,2); sand(flat($L));
for my $b([40,$c{red},$c{redD},$c{redH},-8],[78,$c{blue},$c{blueD},$c{blueH},6]){ my($bx,$m,$d,$h,$lean)=@$b; for my $y(8..$L+6){ my $cxm=$bx+int(($L-$y)*$lean/80); my $half=int(9*sin(3.14159265*(($y-8)/($L-2.0)))**0.6)+1; for my $x($cxm-$half..$cxm+$half){ my $f=($x-($cxm-$half))/(2*$half+1); put($x,$y,$f<0.25?$h:($f<0.7?$m:$d)); } put($cxm,$y,$c{cream}) if $y>14 && $y<$L-4; } }
castshadow(34,120,$L,3);
# 11 sandcastle
win(11,2); sand(flat($L));
{ for my $k(0..2){ my $x0=34+$k*22; my $h=($k==1)?44:30; for my $x($x0..$x0+19){ for my $y($L-$h..$L-1){ my $f=($x-$x0)/19.0; my $col=$f<0.3?$c{sandL}:($f<0.7?$c{sandM}:$c{sandS}); $col=$c{sandL} if (($x+$y)%9)==0; $col=$c{sandK} if (($x*3+$y)%13)==0; put($x,$y,$col); } for my $x($x0..$x0+19){ put($x,$L-$h,$c{outline}) if (($x-$x0)%6)<3; } rect($x0,$L-$h-5,$x0+2,$L-$h-1,$c{sandM}) if 0; } }
    rect(66,$L-12,76,$L-1,$c{woodO}); rect(67,$L-11,75,$L-1,$c{sandK});
    for my $y($L-60..$L-45){ put(85,$y,$c{woodM}); } for my $x(86..95){ put($x,$L-58,$c{red}); put($x,$L-57,$c{red}); put($x,$L-56,$c{redD}); } castshadow(30,100,$L,3); }
# 12 beach ball and towel
win(12,2); sand(flat($L));
{ for my $y($L-3..$L+5){ for my $x(20..84){ my $stripe=int(($x-20)/8)%2; put($x,$y,$stripe?$c{frost}:$c{red}); } } rect(20,$L+5,84,$L+6,$c{redD}); 
  my ($bx,$by,$br)=(96,$L-14,13); for my $y(-$br..$br){ for my $x(-$br..$br){ my $d=sqrt($x*$x+$y*$y); next if $d>$br; my $a=atan2($y,$x); my $seg=int(($a+3.14159265)/(3.14159265/3))%3; my $col=$seg==0?$c{red}:($seg==1?$c{frost}:$c{blue}); $col=$c{redD} if $seg==0&&($x+$y)>$br*0.6; $col=$c{creamD} if $seg==1&&($x+$y)>$br*0.6; $col=$c{blueD} if $seg==2&&($x+$y)>$br*0.6; $col=$c{redH} if $seg==0&&($x+$y)<-$br*0.8; $col=$c{woodO} if $d>$br-1; put($bx+$x,$by+$y,$col); } }
  castshadow(86,112,$L,2); }
# 13 big blue and white parasol (leaning feel through colours only)
win(13,2); sand(flat($L)); parasol(63,10,40,$c{blue},$c{blueD},$c{blueH},$c{frost},$c{creamD},$c{frost},$L);
# 14 crate and barrel stack (wood, shaded)
win(14,2); sand(flat($L));
{ for my $y($L-36..$L-1){ for my $x(20..55){ my $f=($y-($L-36))/36; my $col=woodtone($f*0.9,$x,$y); $col=$c{woodO} if $x==20||$x==55||$y==$L-36||$y==$L-1; $col=$c{woodD} if abs(($x-20)-($y-($L-36)))<2||abs(($x-20)-(35-($y-($L-36))))<2; $col=$c{woodH} if $y==$L-35&&$x>20&&$x<55; put($x,$y,$col); } }
  for my $y($L-40..$L-1){ for my $x(64..92){ my $dx=($x-78)/14.0; my $bul=1-0.12*(1-abs(($y-($L-20))/20.0)**2)*0; my $f=($x-64)/28.0; my $col=woodtone($f,$x,$y); $col=$c{woodO} if $x==64||$x==92; $col=$c{woodD} if ($y-($L-40))%12==0||($y-($L-40))%12==1; $col=$c{shade2} if 0; put($x,$y,$col); } rect(64,$L-40,92,$L-40,$c{woodH}); }
  castshadow(18,98,$L,3); }
# 15 life ring on a post
win(15,2); sand(flat($L)); post(58,24,$L+6);
for my $y(-18..18){ for my $x(-18..18){ my $d=sqrt($x*$x+$y*$y); next if $d>18||$d<8; my $seg=int((atan2($y,$x)+3.14159265)/(3.14159265/4))%2; my $col=$seg?$c{frost}:$c{red}; $col=$seg?$c{creamD}:$c{redD} if ($x+$y)>8; $col=$seg?$c{frost}:$c{redH} if ($x+$y)<-14; $col=$c{woodO} if $d>17.2||$d<8.8; put(64+$x,34+$y,$col); } }
castshadow(50,84,$L,3);
# ================= row 3: corkscrews (2 wide) =================
sub corkscrew{ my($rails)=@_; # a wooden screw lying on the sand: a shaded cylinder (256 wide) with a raised helical thread, rounded end caps
 sand(sub{ $L }); my ($y0,$hh)=(40,48);
 for my $x(12..243){ my $ex=$x<28?($x-12)/16.0:($x>227?(243-$x)/16.0:1); $ex=1 if $ex>1; my $inset=int((1-sqrt(1-(1-$ex)**2))*14); 
   for my $d(0..$hh){ next if $d<$inset||$d>$hh-$inset; my $f=($d-$inset)/($hh-2*$inset+0.0001); my $col=woodtone($f*0.9,$x,$y0+$d);
     my $ph=(($x+$d*0.8)%32); # thread: diagonal band, lit on its upper edge, dark on its lower
     if($ph<3){ $col=$c{woodO} } elsif($ph<8){ $col=$f<0.5?$c{woodH}:$c{woodL} } elsif($ph<12){ $col=$c{woodS} }
     put($x,$y0+$d,$col); } }
 for my $d(0..$hh){ put(11,$y0+$d,$c{woodO}) if $d>10&&$d<$hh-10; put(244,$y0+$d,$c{woodO}) if $d>10&&$d<$hh-10; }
 post(44,$y0+$hh,127); post(122,$y0+$hh,127); post(200,$y0+$hh,127);
 castshadow(14,242,$L,4);
 if($rails){ rail(14,241,$y0-26,$y0); } }
win(0,3,2); corkscrew(0);
win(2,3,2); corkscrew(1);
# ================= rows 4-5: wooden loop-de-loop (2x2) at columns 0-1 =================
win(0,4,2,2);
{ my ($cxm,$cym,$ri,$ro)=(128,120,104,120); # running surface radius 104, wood band to 120
  sand(sub{ 224 }); # the ground through the bottom of the loop (y=224 in the 2x2 window)
  # struts behind the loop: two diagonal braces and four posts
  for my $s(-1,1){ for my $i(0..60){ my $x=128+$s*(70+$i); my $y=190+$i; for my $t(0..4){ put($x+$t*$s,$y,$c{woodM}); } put($x,$y,$c{woodO}); } }
  for my $x(20,92,148,220){ post($x,150,236) if 0; }
  for my $y(0..255){ for my $x(0..255){ my $dx=$x-$cxm; my $dy=$y-$cym; my $d=sqrt($dx*$dx+$dy*$dy); next if $d<$ri||$d>$ro;
      my $ang=atan2($dy,$dx); my $seg=int(($ang+3.14159265)/(2*3.14159265)*40); my $f=($d-$ri)/($ro-$ri);
      my $col=$c{woodM}; $col=$c{woodL} if $f<0.2; $col=$c{woodD} if $f>0.78; $col=$c{woodO} if $d<$ri+0.8||$d>$ro-0.8; 
      my $edge=(($ang+3.14159265)/(2*3.14159265)*40)-$seg; $col=$c{woodD} if $edge<0.07 && $f>0.2 && $f<0.8;
      $col=$c{frost} if $d<$ri+1.6 && $d>=$ri+0.8; 
      put($x,$y,$col); } }
  # cross ties: bolts at every 5th segment
  for my $k(0..39){ my $a=-3.14159265+($k+0.5)*2*3.14159265/40; my $x=$cxm+($ri+ ($ro-$ri)/2)*cos($a); my $y=$cym+($ri+($ro-$ri)/2)*sin($a); put($x,$y,$c{woodO}) if $k%2==0; }
  # the sand above the ground line is clipped inside the loop: re-draw sand surface band over the ring's foot
  for my $x(0..255){ for my $y(224..255){ put($x,$y,sandpx($x,$y,$y-224)); } }
  # the foot of the ring sinks into the sand; keep the front edge of the wood visible just above it
  for my $x(104..152){ put($x,222,$c{woodO}); }
}
# ---- write ----
open my $o,'>:raw','fg.pam' or die;
print $o "P7\nWIDTH $W\nHEIGHT $H\nDEPTH 4\nMAXVAL 255\nTUPLTYPE RGB_ALPHA\nENDHDR\n";
for my $p(@px){ print $o $p?pack('CCCC',($p>>16)&255,($p>>8)&255,$p&255,255):pack('CCCC',0,0,0,0); }
close $o;
