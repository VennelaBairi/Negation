#!/usr/bin/perl

use Getopt::Long;
GetOptions("help!"=>\$help,"path=s"=>\$vibh_home,"input=s"=>\$input,"output=s",\$output);
print "Unprocessed by Getopt::Long\n" if $ARGV[0];
foreach (@ARGV) {
	print "$_\n";
	exit(0);
}

if($help eq 1) {
	print "Telugu Generator  - Generator Version 0.91\n(9th Sep 2008 )\n\n";
	print "usage : perl ./tel_gen.pl --path=/home/tel_gen [-i inputfile|--input=\"input_file\"] [-o outputfile|--output=\"output_file\"] \n";
	print "\tIf the output file is not mentioned then the output will be printed to STDOUT\n";
	exit(0);
}

if($vibh_home eq "") {
	print "Please Specify the Path as defined in --help\n";
	exit(0);

}

require "$vibh_home/API/shakti_tree_api.pl";
require "$vibh_home/API/feature_filter.pl";

open(ROOTDICT,"$vibh_home/data-src/tel/wrdg-root");
@ROOTS = <ROOTDICT>;
chomp(@ROOTS);

open(FEATUREVALUE,"$vibh_home/data-src/tel/feature_value");
@FEATURE = <FEATUREVALUE>;
chomp(@FEATURE);

open(SEFEATUREVALUE,"$vibh_home/data-src/tel/second_fe");
@SEFEATURE = <SEFEATUREVALUE>;
chomp(@SEFEATURE);

open(SUFFINFO,"$vibh_home/data-src/tel/suff_info");
@SUFF = <SUFFINFO>;
chomp(@SUFF);

open(COMPLX,"$vibh_home/data-src/tel/complxverb");
@COM = <COMPLX>;
chomp(@COM);

open(NUMCOMPLX,"$vibh_home/data-src/tel/num-suff");
@NUMCOM = <NUMCOMPLX>;
chomp(@NUMCOM);

%root_hash = ();
foreach $root_1 (@ROOTS) {
	($root,$lcat,$pdgm) = split(/\,/,$root_1);
	$key = $root."___".$lcat;
	$root_hash{ $key } = $pdgm;
}

%verb_root = ();
foreach $root_2 (@COM) {
	($lcat,$tam,$temp) = split(/\s+/,$root_2);
	$key = $lcat."___".$tam;
	$verb_root{ $key } = $temp;
}

$num = @FEATURE;
%feat_hash = ();
for( $i = 0; $i < $num; $i++) {
	$feat_1 = $FEATURE[$i];
	($lcat,$suffix,$g,$n,$p) = split(/\s+/,$feat_1);
	$line_num = $i+1;
	$key = $lcat."___".$suffix."___".$g."___".$n."___".$p;
	$feat_hash{ $key } = $line_num;
}

$num2 = @SEFEATURE;
%feat_hash2 = ();
for( $i = 0; $i < $num2; $i++) {
	$feat_2 = $SEFEATURE[$i];
	($lcat,$suffix,$g,$n,$p) = split(/\s+/,$feat_2);
	$line_num = $i+1;
	$key2 = $lcat."___".$suffix."___".$g."___".$n."___".$p;
	$feat_hash2{ $key2 } = $line_num;
}
%num_suff_2 = ();
foreach $root_3 (@NUMCOM) {
	#print "$root_3\n"; 
	($tam,$temp2) = split(/\,/,$root_3);
	$key = $tam;
	$num_suff_2{ $key } = $temp2;
}

%suff_hash = ();
foreach $suff_1 (@SUFF) {
	($add,$del,$pdgm,$junk,$line_num) = split(/\,/,$suff_1);
	$key = $pdgm."___".$line_num;
	$suff_hash{ $key } = $add."___".$del;
}

%num_suff_2 = ();
foreach $root_3 (@NUMCOM) {
	#print "$root_3\n"; 
	($tam,$temp2) = split(/\,/,$root_3);
	$key = $tam;
	$num_suff_2{ $key } = $temp2;
}

sub tel_gen {
	&read($input);
	@nodes=&get_leaves();
	foreach $node (@nodes) {
		$fsSt = &get_field($node,4);
		$fsSt1 = &get_field($node-1,4);
		$pos= &get_field($node,3);
		$pos1= &get_field($node-1,3);
		$tkn= &get_field($node,2);
		$fs_array = &read_FS($fsSt);
		$fs_array1 = &read_FS($fsSt1);

		@lex = &get_values("lex", $fs_array); 		$root = $lex[0];
		@cats = &get_values("cat", $fs_array); 		$lcat = $cats[0];
		@tams = &get_values("vib", $fs_array); 		$tam = $tams[0];
		@suff = &get_values("tam", $fs_array); 		$suff = $suff[0];
		@kase = &get_values("cas", $fs_array); 		$kase = $kase[0];
		@gens = &get_values("gen", $fs_array); 		$gen = $gens[0];
		@nums = &get_values("num", $fs_array); 		$num = $nums[0];
		@pers = &get_values("per", $fs_array); 		$per = $pers[0];

		@lex1 = &get_values("lex1", $fs_array1); 		$root1 = $lex1[0];
		@cats1 = &get_values("cat", $fs_array1); 		$lcat1 = $cats1[0];
		@tams1 = &get_values("vib", $fs_array1); 		$tam1 = $tams1[0];
		@suff1 = &get_values("tam", $fs_array1); 		$suff1 = $suff1[0];
		@kase1 = &get_values("cas", $fs_array1); 		$kase1 = $kase1[0];
		@gens1 = &get_values("gen", $fs_array1); 		$gen1 = $gens1[0];
		@nums1 = &get_values("num", $fs_array1); 		$num1 = $nums1[0];
		@pers1 = &get_values("per", $fs_array1); 		$per1 = $pers1[0];


		$tam=~s/^-|\^//g;
		$tam=~s/\+/_/g;
		# since 2p,sg,neg and 3p,n,pl,neg agreement are same as nuvvu rAvu and avi rAvu; the gnp is changed to the generic one.
		if(($gen eq "n")&&($num eq "pl")&&($per eq "3")&&($tam eq "a")) {
			#vinabadu,v,n,sg,2,o,a,Awu
			#vinabadu,v,n,pl,3,o,a,Awu
			$num="sg"; $per="2";
		}
		if((($tam eq "")||($tam eq "0"))&&($lcat eq "adj")){
			$tam="0";
			if($num eq "sg"){
				if($gen=~/f|n/){
					$gen="fn";	#Nagaraju check for 5.1	wakkuva	QF	<fs af='wakkuva,adj,n,sg,3,any,,' name=kama>
					$per="3";
				}
			}
			if($num eq "pl"){
				if($gem=~/m/){
					$gen="fm";
				}
				else{
					$gen="n";
				}
				$per="3";
			}
			$kase=~s/any//g;
		}
		if(($tam eq "")&&($lcat eq "v")){
			$tam="AjFArWa";	
		}	

		if($tam eq "adaM_ki"){
			$gen = "n"; $per = "3";
		}
		if(($root=~/-0/)||(($root=~/^\@-$/)&&($tam eq "yoVkka"))){
			$root="";
			$tam="";
		}

		if($root=~/^\@-$/){
			$root="";
		}
		$root=~s/^\@-//g;

		#if(($tam=~/^0/)||($tam=~/^0_/)) # to make common
		if((($tam=~/^0/)||($tam=~/^0_/))&&($tam!~/_[oeUIVEA]$/)) {
			$tam=~s/^0_//g;
			$tam=~s/^0//g;
		}

		if($tam=~/[yn]aMxu/) {
			$tam="aMxu";
		}

		if($tam eq "") {
			$tam = "0";
		}
		if($tam=~/^-/) {
			$tam =~s/^-//g;
		}
		if($tam eq "yoVkka"){
			if((($lcat eq "n")&&($num eq "pl"))||($lcat eq "pn")||($lcat eq "nst")){
				$tam="0";
				$kase="o"
			}
		}

		if(($pos eq "QC")&&($lcat eq "n")&&($num ne "pl")) {
			$num="sg";
		}
		if($tam=~/_oV$/) {
			$tam=~s/_oV$/_o/g;
		}
		if($tam=~/wAnu$/)
		{
			$tam=~s/wAnu$/0_e/g;
		}

		if($tam=~/_ne$/) {
			$tam="0";
		}
		if(($lcat eq "pn")&&($per eq "any")){	
			$per="3";
		}
		if($tam eq "a+aMdi"){
			$tam="AjFArWa";
		}
		if((($lcat eq "n")||($lcat eq "pn"))&&($tam eq "AjFArWa")) {
			$tam="0";
		}
		elsif(($lcat eq "v")&&($tam eq "AjFArWa")) {
			$gen="null";
			if($num eq "any"){
				$num = "pl";
				$per="2";
			}
		}
		elsif(($lcat eq "v")&&($tam eq "0")&&($gen eq "f")) {
			$tam="i";
		}
		if(($root eq "0")&&($tam eq "ani")){
			$root=$tam;
			$tam="";
		}
		## PARAMESH 29 Aug 2011##
		if(($root eq "nIvu" or $root eq "nuvvu")&&($lcat eq "pn")&&($num eq "pl")) { $root="mIru"; $num="pl"; }
		#print "$tam\n";
		if(($root eq "wIsuko")&&($lcat eq "v")&&($pers eq "2")) { $gend="any"; $num="pl"; $pers="2"; $tam="AjFArWa";}
		if($root eq "axi"){ $lcat="pn"; }
		##Paramesh 030211
		if(($root eq "axi")&&($tam eq "varaku")){ $root="aMwa"; }
		if(($root eq "ixi")&&($suff eq "varE")){ $root="iMwa"; $tam="varaku";}
		if(($root eq "ixi")&&($tam eq "e")){ $tam="0_e"; }
		if(($root eq "axi")&&($tam eq "e")){ $tam="0_e"; }
		if(($root eq "axi")&&($num eq "pl")&&($kase eq "d")){ $root="avi"; }
		if(($root eq "ixi")&&($num eq "pl")&&($kase eq "d")){ $root="ivi"; }
		#if(($root eq "axi")&&($tam eq "lo")){ $root="aMxu"; }
		#if(($root eq "axi")&&($tam eq "mUlaMgA")){ $root="aMxu"; }
		#if(($root eq "ixi")&&($tam eq "mUlaMgA")){ $root="iMxu"; }
		#if(($root eq "geVluvu")&&($tam eq "A")){ $gen="fn"; $num="sg"; $per="3";}
		if(($root eq "avvu")&&($tam eq "Ena_xi")){ $root="ayinaxi"; }
		if(($lcat eq "v")&&($tam eq "adaM_ni")&&($root!~/ccu$/)){ $root="$root"."adAnni"; }
		if(($lcat eq "v")&&($tam eq "adaM_ki")){ $gend="any"; $num="sg"; $per="any" }
		if(($lcat eq "v")&&($tam eq "an_kUdaxu")){ $tam="a_kUdaxu"; }
		if(($lcat eq "v")&&($tam eq "an_vaccu")){ $tam="a_vaccu"; }
		if(($lcat eq "v")&&($tam eq "xA_A")){ $gen="any"; $num="pl"; $per="1"; }
		if(($root eq "anni")&&($lcat eq "n")&&($num eq "sg")){ $lcat="pn"; $num="pl";}
		##if(($root eq "wAnu")&&($tam eq "ki_e")){ $root="wanu";}
		##if(($root eq "wAnu")&&($lcat eq "pn")){ $root="wanu";}
		if(($root eq "koVnni")&&($tam eq "ni")){ $lcat="pn"; $gend="any"; $num="pl"; $per="any" }
		if($root eq "nI"){ $root="nIvu";}
		if(($root eq "ki")&&($num eq "pl")){ $num="sg";}
		##if(($lcat eq "v")&&($tam eq "adaM_ki")&&($root!~/ccu$/)){ $root="$root"."adAniki"; }
		if(($lcat eq "n")&&($tam eq "e")&&($root=~/aM$/)&&($num eq "sg")){ $tam="0_e"; }
		#if(($lcat eq "n")&&($tam=~/gA+ne/)) { $root="$root"."gAne"; }
		##if(($lcat eq "n")&&($tam eq "ni_e")){ $tam="e"; }
		##if(($root eq "kalugu")&&($lcat eq "v")){ $gend="any"; $num="any"; $per="any" }
		##Paramesh 030211
		#	if(($root eq "moVxalu")&&($lcat eq "n")) { $num="sg";}
		##.1	xevAlayaM	NN	<fs af='xevAlayaM,n,n,sg,any,o,lopala,lopala'>
		##print "case is --$kase\n";

		if(($tam eq "lopala")&&($kase eq "o")) {$kase=~s/o/d/; $root=$root._.$tam;}
		if(($root eq "0")&&($lcat eq "n")){ $num="sg";}
		####if(($root eq "wAnu")&&($num eq "sg")&&($kase eq "o")){ $num="wana";}
		##if(($root eq "wAnu")&&($num eq "sg")&&($kase eq "o")){ $num="wana";}
		if(($root eq "nAdu")&&($lcat eq "n")){ $num="sg";}
		if(($root eq "AgaRtu")&&($lcat eq "n")){ $num="sg";}
		##print "$tam--case is --$kase\n";
		##########################################
		if($lcat eq "n"){
			if($num eq "any") {
				$num="sg";
			}
			$gen="null";
			$per="null";
			if($tam eq "ku") {
				$tam = "ki";
			}
		}
		if($lcat eq "num") {
			if($gen eq "m" or $gen eq "f") {
				$gen = "fm";
				$num = "pl";
				$per="null";
			}
			elsif($gen ne "n") {
				$gen="null";
				$num="null";
				$per="null";
			}
			if($tam=~/_V/){
				$tam=~s/_V$//g;
			}
			if($tam=~/^V$/){
				$tam=~s/0_V$//g;
			}
		}
		if(($tam eq "lu")&&($num eq "pl")) {
			$tam ="0";
		}
		if($root eq "0") {
			$tam = "";
		}

		if(($root eq "rA")&&($lcat eq "v")) {
			$root="vaccu";
		}
		if(($tam eq "a")&&($num eq "any")){
			$gen="fm";
			$num="sg";
		}

		if((($tam eq "wA")||($tam eq "a")||($tam eq "A")||($tam eq "wunn")||($tam eq "iwi"))&&($per eq "")) {
			$per="3";
		}

		if((($tam eq "ina")||($tam eq "e"))&&($gen ne "any")&&($per ne "any")) {
			if($num eq "sg"){
				if($gen eq "m"){
					$per="3";
					$tam=$tam."_vAdu";
				}
				if(($gen eq "f")||($gen eq "n")){
					$per="3";
					$gen ="fn";
					$tam=$tam."_xi";
				}
			}
			if($num eq "pl"){
				if($gen=~/m/){
					$per="3";
					$tam=$tam."_vAlYlu";
				}
				else{
					$per="3";
					$tam=$tam."_vi";
				}
			}
		}

		if($lcat eq "adv") {
			$gen="null";
			$per="null";
			$num="null";
			if($tam eq "ki") {
				$tam ="ku";
			}
			elsif($tam eq "ni") {
				$tam ="nu";
			}
		}

		if($lcat eq "pn") {

			#Date: 25-10-2009
			#wheather d is always to be declared as 0 conjunction
			#where as o disjoint with the specification of 0

			#if(($tam ne "")||($tam eq "0")) {
			#$kase="d";
			#}
			#else{
			#$kase="o";
			#}
			#print "I am here with $num\n";
			if(($root eq "nenu")&&($num eq "pl")) {
				$root="memu";
			}

			if(($root=~/wanu/)&&($per eq "3")&&($suff!~/^ne/)) {
				if($suff=~/_dist/){
					if(($num eq "sg")&&($tam ne "ki")) {
						if($gen eq "m") {
							$root ="vAdu";
						}
						elsif(($gen eq "n")||($gen eq "any")) {
							$root="axi";
						}
						elsif($gen eq "f") {
							$root="AmeV";
						}
					}
					if($num eq "pl") {
						if(($gen eq "n")&&($tam eq "0")) {
							$root="avi";
						}
						elsif(($gen=~/n/)&&($tam ne "0")) {
							$root="axi";
						}
						elsif($gen=~/m/) {
							$root ="vAru";
						}
						else {
							$root ="wAmu";
							$num="sg";
						}
					}
				}
				elsif($suff=~/_prox|_relat/){
					if(($num eq "sg")&&($tam ne "ki")) {
						if($gen eq "m") {
							$root ="vAdu";
						}
						elsif(($gen eq "n")||($gen eq "any")) {
							$root="ixi";
						}
						elsif($gen eq "f") {
							#changed on 10 Aug 09
							$root="ixi";
							#$root="ImeV";
						}
					}
					if($num eq "pl") {
						if(($gen eq "n")||($gen eq "any")) {
							$root="ixi";
						}
						elsif(($gen eq "n")||($gen eq "any")&&($tam ne "0")) {
							$root="ixi";
						}
						else {
							$root ="vIlYlu";
						}
					}
				}
				else{
					if(($num eq "sg")&&($tam ne "ki")) {
						$root="axi";
					}
					elsif(($tam eq "0")&&($num eq "pl")) {
						$root="avi";
					}
				}

			}

			if(($root=~/vaha|wanu|axi/)&&($suff=~/_dist/)&&($per eq "3")&&($suff!~/^ne/)){
				if($num eq "sg") {
					if($gen eq "m") {
						$root ="vAdu";
					}
					elsif($gen eq "f") {
						$root ="AmeV";
					}
					else{
						$root="axi";
					}
				}
				elsif($num eq "pl")
				{
					if($gen eq "n")
					{
						if($tam eq "0")
						{
							$root="avi";
						}
						else{
							$root="axi";
						}
					}
					else{
						$root="vAru";
					}
				}
			}
			if((($root eq "e")||($root eq "eVvaru"))&&($suff=~/_interr/)&&($per eq "3")){
				if($num eq "sg") {
					if($gen eq "m") {
						$root="eVvadu";
					}
					elsif($gen eq "f") {
						$root="emeV";
					}
					elsif($gen eq "n"){
						$root="exi";
					}
				}
				elsif($num eq "pl"){
					if($gen eq "n"){
						$root="evi";
					}
					else{
						$root="eVvaru";
					}
				}
			}
			if(($root eq "vAru")||($root eq "memu")||($root eq "vAlYlu")||($root eq "avi")||($root eq "vIlYlu")||($root eq "eVvaru")||($root eq "oVkaru"))
			{
				$num="pl";
			}
			if(($root eq "nenu")&&($suff=~/_exclu/)&&($per eq "1")&&($num eq "pl")){
				$root="memu";
			}
			if(($root=~/nIvu|nuvvu/)&&($per eq "2")&&($num eq "pl")){
				$root="mIru";
			}
			$gen="null";
			$per="null";
			if($tam eq "ku") {
				$tam ="ki";
			}
			if(($root eq "nuvvu")&&($tam ne "0")&&($num eq "sg")) {
				$root ="nIvu";
			}
		}

		if($root eq "0") {
			$root="";
		}
		if($root=~/amu$/) {
			$root=~s/amu/aM/;
		}

		if($lcat eq "v"){
			if($root eq "koVn") {
				$root="koVnu";
			}
			elsif($root eq "nAraMBiMcu") {
				$root="AraMBiMcu";
			}
			elsif($root eq "paracu") {
				$root="paruvu";
			}
			elsif($root eq "walacu") {
				$root="waluvu";
			}
			#Blocked because it was not able to generate xalacu with tam=""
			#on 05-02-2011
			#	elsif($root eq "xalacu") {
			#		$root="xaluvu";
			#	}
			#stopped on 030709 because of kattiMcina 
			#if(($gen eq "n")&&($num eq "sg")&&($per eq "3")&&($tam eq "ina"))
			#{
			#	$tam ="A";
			#}
		}


		##########	
		if($per eq "2h")
		{
			$gen="any";
			$per="2";
			$num="pl";
		}
		if(($per eq "1")&&($num eq "pl")){
			$gen="null";
		}
		if(($per eq "2")&&($num eq "pl")){
			if($gen=~/f|m/){
				$gen="f";
			}
		}
		if(($tam eq "iwi")&&($per eq "3"))
		{
			$num="pl";
			$gen="n";
		}
		elsif($gen eq "fm") {
			if(($per eq "any")){
				if($num eq "sg"){
					$gen="fn";
				}
			}
			elsif($per eq "3") {
				$num="pl";
			}
		}
		elsif(($per eq "3")&&($num eq "pl")&&(($gen=~/f|m/)||($tam eq "a"))){
			$gen="fm";
		}
		elsif((($num eq "pl") &&  (($per eq "3")||($per eq "any")||($per eq "2")))&&(($gen eq "m")||( $gen eq "f")||($gen eq "fn")||($gen eq "")||($gen eq "n")||($gen eq "any"))) {
			if(($per ne "3")&&($gen ne "n")){
				$gen="fm";
			}
			if(($lcat eq "v")&&($per eq "3")&&($num eq "pl")){
				$gen="n";
			}
			if(($num eq "pl")&&($per eq "2")) {
				$per = "3";
			}
			if(($per eq "3")&&($gen ne "n")&&($num eq "pl")){
				$gen ="fm";
			}

		}
		elsif((($num eq "sg")&&(($per eq "3")||($per eq "any")))&&(($gen eq "f")||( $gen eq "n")||($gen eq "any"))&&($lcat ne "adj")) {
			$gen="fn";
		}
		elsif(($num eq "pl" &&  $per eq "1")&&(($gen eq "f")||( $gen eq "n")||($gen eq "m")|($gen eq "any")||($gen eq "fm"))) {
			$gen="null";
		}
		elsif(($num eq "pl" &&  $per eq "2")&&($gen=~/f|m|any/)) {
			$gen="null";
		}
		elsif(($num eq "sg" )&&(($per eq "1")||($per eq "2"))) {
			$gen="null";
		}
		elsif(($num eq "sg" )&&($gen eq "m")) {
			$per="3";
		}
		elsif($gen eq "fn") {
			$num="sg";
			$per="3";
		}
		if(($tam=~/\+/)||($tam=~/^0\+/)) {
			$tam=~s/^0\+//g;
			$tam=~s/\+/_/g;
		}
		if(($tam eq "ti")||($kase eq "o")) {
			if(($tam eq "")||($tam eq "0")||($tam eq "\@")||($tam eq "ti")) {
				$tam="obl";
			}
		}

		if($tam=~/\@/) {
			$tam="0";
		}
		if($gen eq "") {
			$gen="null";
		}
		if($num eq "") {
			$num="null";
		}
		elsif($num eq "s") {
			$gen="sg";
		}
		if($per eq "") {
			$per="null";
		}
		#if((($num eq "any")&&($per eq "any"))&&($gen eq "null")){
		#$num="sg";
		#$per="1";
		#}
		elsif($per eq "any") {
			$per = "3";
		}
		if(($gen eq "null") && ($per eq "3")&& ($num eq "sg")){
			$gen="n";
			$num="pl";
		}
		#below condition was blocked for tam2tel gen
		if(($tam eq "a")&&($gen eq "null")&&($per!~/1|2/)) {
			#		$tam="an";
			$gen="any";
			$num="any";
			$per="any";
		}
		if($tam eq "a_gala") {
			$tam="a_galugu_wA";
			$gen="null";
			$per="1";
			$num="pl";
		}
		$key=$lcat."___".$tam;
		$temp=$verb_root{$key};
		if($temp eq "yes") {
			$gen="any";
			$per="any";
			$num="any";
		}

		$key=$lcat."___".$tam;
		$temp=$verb_root{$key};
		if($temp eq "yes") {
			$gen="any";
			$per="any";
			$num="any";
		}
		$key=$tam;
		$temp2=$num_suff_2{$key};

		if($temp2 eq "yes") {
			$lcat="num";
			$gen="null";
			$per="null";
			$num="null";
		}
		#blocked on 021009 
		#This pronomilization of adj is allowed before verbs but blocked before nouns

		if(($lcat eq "adj")&&($tam ne "0")&&($gen ne "m" or $gen ne "n" or $gen ne "f" or $gen ne "fn"))
		#if($lcat eq "adj")
		{
			$gen="null";
			$num="null";
			$per="null";
		}

		$key = $root."___".$lcat;
		$pdgm = $root_hash{$key};

		if(($lcat eq "n")&&($pdgm eq "")) {
			if($root=~/[AIUeo]$/){
				$pdgm="rikRA";
			}
			elsif($root=~/a$/){
				$pdgm="kota";
			}
			elsif($root=~/i$/){
				$pdgm="gaxi";
			}
			elsif($root=~/u$/){
				$pdgm="meku";
			}
			elsif($root=~/M$|[aAiIuUeVE]mu$/){
				$root=~s/mu$/M/g;
				$pdgm="puswakaM";
			}
			elsif($root=~/velu$/){
				$pdgm="velu";
			}
			elsif($root=~/vaMxa$|Ena$/){
				$pdgm="kota";
			}
			elsif($root=~/paxi$/){
				$pdgm="gaxi";
			}
			elsif($root=~/attu$/){
				$pdgm="koVttu";
			}
			elsif($root=~/du$/){
				$pdgm="snehiwudu";
			}
			elsif(($root=~/lu$/)&&($num eq "pl")){
				$pdgm="pAlu";
			}
			elsif($root=~/u$/){
				$pdgm="meku";
			}
			else{
				$pdgm="kalcar";
			}
			if($num eq "null") {
				$num="sg";	
			}
		}
		if(($lcat eq "adj")&&($pdgm eq "")){
			if($root=~/Ena$/){
				$pdgm="lewa";
			}
		}
		if(($lcat eq "v")&&($pdgm eq "")) {
			if($root=~/veVyyi$|veyu$/){
				$pdgm="ceVyyi";
			}
			elsif($root=~/vaccu$/){
				$pdgm="vaccu";
			}
			#elsif($root=~/badu$/){
			#	$pdgm="padu";
			#}
			elsif($root=~/unna$|uMdu$|uMcu$/){
				$root=~s/unna$|uMcu$/uMdu/g;
				$pdgm="uMdu";
			}
			elsif($root=~/ceVyyi$/){
				$pdgm="ceVyyi";
			}
			elsif($root=~/padu$/){
				$pdgm="padu";
			}
			elsif($root=~/koVnu$|koVn$/){
				$pdgm="koVnu";
			}
			elsif($root=~/ttu$/){
				$pdgm="peVttu";
			}
			elsif($root=~/manu$|koVn$|koVnu$/){
				$pdgm="koVnu";
			}
			elsif($root=~/vaccu$/){
				$pdgm="vaccu";
			}
			elsif($root=~/ceVppu$/){
				$pdgm="ceVppu";
			}
			elsif($root=~/virugu$|pagulu$/){
				$pdgm="poVg?du";
			}
			elsif($root=~/iMcu$/){
				$pdgm="cUpiMcu";
			}
			elsif($root=~/lu$/){
				$pdgm="pAlu";
			}
			elsif($root=~/cUpu$|[px]annu$/){
				$pdgm="pannu";
			}
			elsif($root=~/po$|povu$/){
				$root=~s/povu$/po/g;
				$pdgm="po";
			}
			elsif($root=~/alugu$/){
				$pdgm="poVg?du";
			}
		}

		if(($lcat eq "v")&&($pdgm eq "veVlYlu")){
			$root=~s/lYlYu$/lYlu/g;
		}

		if(($lcat eq "pn")&&($gen eq "null")&&($num eq "any")){
			$gen ="null";
			$num="sg";
			$per="null";
		}


		$key = $lcat."___".$tam."___".$gen."___".$num."___".$per;
		$line_num = $feat_hash{$key};

		#print "iam here |root=$root| and  |key=$key| pdgm is |$pdgm| and line_num is |$line_num|tam=$tam\n";
		if(($lcat eq "v")&&($line_num eq "")){
			$key = $lcat."___".$tam."___fn___sg___3";
			$line_num = $feat_hash{$key};
		}

		#print "iam here $key pdgm is |$pdgm| and line_num is |$line_num| and |key=$key|\n";
		if(($root eq "wAnu")&&((($line_num ge 1639)&&($line_num le 1680))||(($line_num ge 1774)&&($line_num le 1810)))){ $pdgm = "wanu"; $root = "wanu"}

		$key = $pdgm."___".$line_num;
		$add_del = $suff_hash{$key};
		($add,$del) = split(/\_\_\_/,$add_del);
		#print "iam here with $key|$add_del\n";

		if(($pdgm eq "goyi")&&($del=~/^y/)){
			if($root=~/Vyyi/){
				#$del="Vyyi";
				$del="Vy".$del;
				$del=~s/Vyyy/Vyy/g;
			}
			elsif($root=~/yyi/){
				$del="yyi";
			}
		}

		#print "iam here with $key and $add_del\n";
		$root  =~s/$del$//g;
		@adds = split(//,$add);
		@adds = reverse(@adds);
		$add = join('',@adds);

		#print "$root|$add\n";
		#print "iam e here with $root $gen $num $per  and |$pdgm| |tam=$tam| and |line-no=$line_num|del=$del |add=$add|\n";
		#print "iam here with del=$del add=$add\n";
		#if((($add eq "")&&($pdgm=~/pAlu|maMxi/))&&(($lcat eq "n")||($lcat eq "pn"))&&(($tam ne "0")))
		if(($pdgm=~/axi|exi|e|ixi|wamaru|wamanu|wAnu/)&&($lcat eq "pn")&&($tam ne "0")&&($add eq "")) {
			$key = $lcat."___".$tam."___".$gen."___".$num."___".$per;
			$line_num = $feat_hash2{$key};
			$key2 = $pdgm."___".$line_num;
			$add_del = $suff_hash{$key2};
			($add,$del) = split(/\_\_\_/,$add_del);
			$root  =~ s/$del$//g;
			@adds = split(//,$add);
			@adds = reverse(@adds);
			$add = join('',@adds);
		}

		if(($pdgm=~/pAlu|maMxi/)&&(($lcat eq "n")||($lcat eq "pn"))&&(($tam ne "0"))) {
			$num="pl";
			$key = $lcat."___".$tam."___".$gen."___".$num."___".$per;
			$line_num = $feat_hash2{$key};
			$key2 = $pdgm."___".$line_num;
			$add_del = $suff_hash{$key2};
			($add,$del) = split(/\_\_\_/,$add_del);
			$root  =~ s/$del$//g;
			@adds = split(//,$add);
			@adds = reverse(@adds);
			$add = join('',@adds);
		}

		if($tam eq "yoVkka"){
			$padd=$add;
			$add=~s/yoVkka$//g;
			if($add eq ""){
				$add=$padd;
			}
			$padd="";
		}

		#vowel Hormany of Telugu 

		if((($lcat eq "n")||($lcat eq "v"))&&($pdgm =~/\?/)) {
			if($adds[0] eq "A" or $adds[0] eq "e" or $adds[0] eq "i" or $adds[0] eq "I") {
				$adds[0]="i";
			}
			elsif($adds[0] eq "U" or $adds[0] eq "o") {
				$adds[0]="u";
			}
			$tma=$adds[0];

			if(($root=~/[^AaIiuUeEoO]/)&&($root!~/^$tma/)&&($adds[0]=~/[AaiIuUeE]/) && 0){
				if($add=~/^$tma[^aAiIuUeEoOV]$tma/){
					$add=~s/^$tma[^aAiIuUeEoOV]$tma/$tma/g;
				}
				else{
					$add=~s/^$tma[^aAiIuUeEoOV]/$tma/g;
				}
				$root=~s/$del/$tma/g;
			}
			elsif($adds[0]=~/[AaiIuUeE]/){
				@tt=split(/[AaiuUIeoE]/,$root);
				$pre=$tt[0].$adds[0];
				$pre2=$tt[0].$del;
				$root=~s/$del/$adds[0]/g;
				if($root!~/^$pre/){
					$root=~s/$pre/$pre2/g;
				}
			}
		}
		#if(($tam eq "gA")&&($add eq "")){
		#print "$tam|$root\n";5.2	##helxIgA	JJ	<fs af='helxI,adj,,sg,2,any,gA,' name=helxI>	overgenerates
		#$root=$root.$tam;
		#}
		if((($lcat eq "avy")&&($add ne ""))||(($lcat ne "v")&&($tam eq "AjFArWa"))) {
			$add="";
			$root=$root.$add;
		}
		elsif(($add eq "")&&($lcat ne "avy")) {
			if(($tam eq "obl")||($tam eq "0"))
			{
				$tam="";
				$add = $tam;
			}
			else  {
				($vwl,$junk2,$junk3) = split (/\_/,$tam);
				if($vwl eq "a")
				{
					$vwl="an";
				}

				$key1 = $root."___".$lcat;
				$pdgm1 = $root_hash{$key1};

				#Checking for the Complex verb list

				$key2=$lcat."___".$vwl;
				$temp1=$verb_root{$key2};


				if(($vwl=~/^wU/)||($vwl=~/^an/)||($temp1 eq "yes"))
				{
					$gen1="any";
					$num1="any";
					$per1="any";
				}
				else {
					$gen1=$gen;
					$num1=$num;
					$per1=$per;
				}

				$key1=$lcat."___".$vwl."___".$gen1."___".$num1."___".$per1;
				$line_num1 = $feat_hash{$key1};

				$key1 = $pdgm."___".$line_num1;

				$add_del1 = $suff_hash{$key1};
				($add1,$del1) = split(/\_\_\_/,$add_del1);


				$root  =~ s/$del1$//g;

				@adds1 = split(//,$add1);
				@adds1 = reverse(@adds1);
				$add1 = join('',@adds1);

				if(($add1 ne "")&&($lcat eq "n" or $lcat eq "pn")) {
					if($junk3 ne "") {
						$root = $root.$add1."_".$junk2."_".$junk3; 
					}
					elsif($junk2 ne ""){
						$root = $root.$add1."_".$junk2; 
					}
				}
				if($lcat eq "v" and $add1 ne "") {
					if($junk3 ne "") {
						$root = $root.$add1."_".$junk2."_".$junk3; 
					}
					elsif($junk2 ne ""){

						$root = $root.$add1.$junk2; 
						#$key3="n"."___".$junk2."___"."null"."___".$num."___"."null";
						#$line_num3 = $feat_hash{$key3};
					}
				}


				if($lcat ne "n" or $lcat ne "pn")
				{
					$key2 = $junk2."___".$lcat;
					$pdgm2 = $root_hash{$key2};
					$key2=$lcat."___".$junk3."___".$gen."___".$num."___".$per;
					$line_num2 = $feat_hash{$key2};

					$key1 = $pdgm2."___".$line_num2;
					$add_del1 = $suff_hash{$key1};
					($add1,$del1) = split(/\_\_\_/,$add_del1);
					$junk2  =~ s/$del1$//g;
					@adds1 = split(//,$add1);
					@adds1 = reverse(@adds1);
					$add1 = join('',@adds1);
					$root2 = $junk2.$add1; 
					$root3 = $root2; 
				}
			}
			if(($lcat eq "adj")&&($add eq "")) {
				$root=$root.$tam;
			}
			if(($lcat eq "n")&&($tam ne "" and $tam ne "0")&&($add eq "")&&($root!~/_/)){
				$key4=$lcat."___obl"."___".$gen."___".$num."___".$per;
				$line_num4 = $feat_hash{$key4};
				$key4 = $pdgm."___".$line_num4;
				$add_del2 = $suff_hash{$key4};
				($add2,$del2) = split(/\_\_\_/,$add_del2);
				$root  =~ s/$del2$//g;
				@adds2 = split(//,$add2);
				@adds2 = reverse(@adds2);
				$add2 = join('',@adds2);

				$tam=~s/_/ /g;
				$root=$root.$add2." ".$tam;
			}
			#Blocked to stop the over generation of vi/xi ###eVnnukovAdu badawAru . 
			if(($temp eq "yes")&&($tams[0]!~/any/)){
				if($gens[0]=~/m/){
					if($nums[0] eq "sg"){
						#	$root=$root."vAdu";
					}
					else{
						#$root=$root."vAlYlu";
					}
				}
				#elsif($gens[0]=~/fn|n/){
				#if($nums[0] eq "sg"){
				#$root=$root."xi";
				#}
				#else{
				#$root=$root."vi";
				#}
				#}
			}
			if(($lcat eq "unk")&&($add eq "")&&($tam ne "")) {
				$root=$root."_".$tam;
			}

			if(($lcat eq "punc")||($gen eq "punc")) {
				if(($root eq "")&&($lcat eq "punc")) { $root="'"; }
				if($gen eq "punc") { $root=","; } 

				#added extra condition to handle punctuations/symbols from new morph Nagaraju 19Feb21
				if($root eq "&exm;" or $root eq "&exm"){ $root="!";}
				if($root eq "&dot;" or $root eq "&dot"){ $root=".";}
				if($root eq "&comma;" or $root eq "&comma"){ $root=","; }
				if($root eq "&lang;" or $root eq "&lang"){ $root="<"; }
				if($root eq "&rang;" or $root eq "&rang"){ $root=">";}
				if($root eq "&frasl;" or $root eq "&frasl"){ $root="/";}
				if($root eq "&qus;" or $root eq "&qus"){ $root="?";}
				if($root eq "&scol;" or $root eq "&scol"){ $root=";";}
				if($root eq "&col;" or $root eq "&col"){ $root=":";}
				if($root eq "&bdquo;" or $root eq "&bdquo"){ $root="\"";}
				if($root eq "&apos;" or $root eq "&apos"){ $root="'";}
				if($root eq "&lsbrs;" or $root eq "&lsbrs"){ $root="[";}
				if($root eq "&rsbrs;" or $root eq "&rsbrs"){ $root="]";}
				if($root eq "&lfbrs;" or $root eq "&lfbrs"){ $root="{";}
				if($root eq "&rfbrs;" or $root eq "&rfbrs"){ $root="}";}
				if($root eq "&pipe;" or $root eq "&pipe"){ $root="|";}
				if($root eq "&equl;" or $root eq "&equl"){ $root="=";}
				if($root eq "&add;" or $root eq "&add"){ $root="+";}
				if($root eq "&minus;" or $root eq "&minus"){ $root="-";}
				if($root eq "&unds;" or $root eq "&unds"){ $root="_";}
				if($root eq "&rcbrs;" or $root eq "&rcbrs"){ $root="(";}
				if($root eq "&lcbrs;" or $root eq "&lcbrs"){ $root=")";}
				if($root eq "&lowast;" or $root eq "&lowast"){ $root="*";}
				if($root eq "&amp;" or $root eq "&amp"){ $root="&";}
				if($root eq "&circ;" or $root eq "&circ"){ $root="^";}
				if($root eq "&perc;" or $root eq "&perc"){ $root="%";}
				if($root eq "&dol;" or $root eq "&dol"){ $root="\$";}
				if($root eq "&hash;" or $root eq "&hash"){ $root="#";}
				if($root eq "&atrat;" or $root eq "&atrat"){ $root="\@";}
				if($root eq "&tilde;" or $root eq "&tilde"){ $root="~";}
				if($root eq "&acute;" or $root eq "&acute"){ $root="`";}
				if($root eq "&lsquo;" or $root eq "&lsquo"){ $root="‘";}
				if($root eq "&rsquo;" or $root eq "&rsquo"){ $root="’";}
				if($root eq "&sbquo;" or $root eq "&sbquo"){ $root="‚";}
				if($root eq "&ldquo;" or $root eq "&ldquo"){ $root="\“";}
				if($root eq "&rdquo;" or $root eq "&rdquo"){ $root="\”";}
				if($root eq "&hellep;" or $root eq "&hellep"){ $root="...";}
			}
			if($gen eq "num") {
				$root=$tkn;
			}
			if(($lcat eq "num")&&($tam ne "")) {
				$root=$root.$tam;
			}
		}
		else { 
			if($root!~/AM$/){
				$root = $root.$add; 
			}
		}
		if($root=~/__/) {
			$root=~s/__/_/g;
		}

		if($root=~/ V|_U/){
			if($root=~/a /){
				$root=~s/a V$/A/g;
				$root=~s/a_U$/A/g;
			}
			elsif($root=~/i /){
				$root=~s/i V$/I/g;
				$root=~s/i_U$/I/g;
			}
			elsif($root=~/u /){
				$root=~s/u V$/U/g;
				$root=~s/u_U$/U/g;
			}
			elsif($root=~/o /){
				$root=~s/o V$/oV/g;
				$root=~s/o_U$/oV/g;
			}
			elsif($root=~/e /){
				$root=~s/e V$/eV/g;
				$root=~s/e_U$/eV/g;
			}
			else{
				$root=~s/ V$/U/g;
			}
		}
		#vowel deletion before and after a vowel(chris-31_june_12 )
		if($root=~/__/) {
			$root=~s/__/_/g;
		}
		elsif(($root=~/-|_/)&&($lcat ne "punc")){
			$root=~s/-|_/ /g;
		}
		if($root=~/e[aiu]|[aiu]e/) {
			$root=~s/[aiu]e|e[aiu]/e/g;
		}
		if($root=~/[iua]a/) {
			$root=~s/[iua]a/a/g;
		}
		elsif($root=~/o[aiu]|[aiu]o/) {
			$root=~s/[aiu]o|o[aiu]/o/g;
		}
		if($root=~/SLASH/) {
			$root='/';
		}
		&modify_field($node,2,$root);
		$root1=""; $root2=""; $root=""; $junk1=""; $junk2=""; $junk3=""; $suff3=""; $suff1="";
		$vwl=""; $vwl1=""; $vwl2=""; $add=""; $add1=""; $adds1=""; $tam="";
	}
}

&tel_gen();
if($output eq "")
{
	&print_tree();
}
else
{
	&print_tree_file($output);
}
