import FloatLib.Floats.Formats.BinaryInterchange.Rounding.Directed.Runtime
import FloatLib.Floats.Formats.BinaryInterchange.Format.Catalog
open FloatLib.Floats.Formats.BinaryInterchange
namespace RltPde001B
set_option maxRecDepth 10000
set_option maxHeartbeats 4000000
theorem case_0001 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest false 0 1).toNatBits = 0 := by decide +kernel
#print axioms case_0001
theorem case_0002 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero false 0 1).toNatBits = 0 := by decide +kernel
#print axioms case_0002
theorem case_0003 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up false 0 1).toNatBits = 0 := by decide +kernel
#print axioms case_0003
theorem case_0004 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down false 0 1).toNatBits = 0 := by decide +kernel
#print axioms case_0004
theorem case_0005 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest true 0 1).toNatBits = 32768 := by decide +kernel
#print axioms case_0005
theorem case_0006 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero true 0 1).toNatBits = 32768 := by decide +kernel
#print axioms case_0006
theorem case_0007 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up true 0 1).toNatBits = 32768 := by decide +kernel
#print axioms case_0007
theorem case_0008 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down true 0 1).toNatBits = 32768 := by decide +kernel
#print axioms case_0008
theorem case_0009 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest false 1 67108864).toNatBits = 0 := by decide +kernel
#print axioms case_0009
theorem case_0010 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero false 1 67108864).toNatBits = 0 := by decide +kernel
#print axioms case_0010
theorem case_0011 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up false 1 67108864).toNatBits = 1 := by decide +kernel
#print axioms case_0011
theorem case_0012 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down false 1 67108864).toNatBits = 0 := by decide +kernel
#print axioms case_0012
theorem case_0013 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest true 1 67108864).toNatBits = 32768 := by decide +kernel
#print axioms case_0013
theorem case_0014 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero true 1 67108864).toNatBits = 32768 := by decide +kernel
#print axioms case_0014
theorem case_0015 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up true 1 67108864).toNatBits = 32768 := by decide +kernel
#print axioms case_0015
theorem case_0016 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down true 1 67108864).toNatBits = 32769 := by decide +kernel
#print axioms case_0016
theorem case_0017 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest false 1 33554432).toNatBits = 0 := by decide +kernel
#print axioms case_0017
theorem case_0018 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero false 1 33554432).toNatBits = 0 := by decide +kernel
#print axioms case_0018
theorem case_0019 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up false 1 33554432).toNatBits = 1 := by decide +kernel
#print axioms case_0019
theorem case_0020 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down false 1 33554432).toNatBits = 0 := by decide +kernel
#print axioms case_0020
theorem case_0021 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest true 1 33554432).toNatBits = 32768 := by decide +kernel
#print axioms case_0021
theorem case_0022 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero true 1 33554432).toNatBits = 32768 := by decide +kernel
#print axioms case_0022
theorem case_0023 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up true 1 33554432).toNatBits = 32768 := by decide +kernel
#print axioms case_0023
theorem case_0024 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down true 1 33554432).toNatBits = 32769 := by decide +kernel
#print axioms case_0024
theorem case_0025 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest false 1 16777216).toNatBits = 1 := by decide +kernel
#print axioms case_0025
theorem case_0026 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero false 1 16777216).toNatBits = 1 := by decide +kernel
#print axioms case_0026
theorem case_0027 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up false 1 16777216).toNatBits = 1 := by decide +kernel
#print axioms case_0027
theorem case_0028 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down false 1 16777216).toNatBits = 1 := by decide +kernel
#print axioms case_0028
theorem case_0029 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest true 1 16777216).toNatBits = 32769 := by decide +kernel
#print axioms case_0029
theorem case_0030 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero true 1 16777216).toNatBits = 32769 := by decide +kernel
#print axioms case_0030
theorem case_0031 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up true 1 16777216).toNatBits = 32769 := by decide +kernel
#print axioms case_0031
theorem case_0032 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down true 1 16777216).toNatBits = 32769 := by decide +kernel
#print axioms case_0032
theorem case_0033 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest false 3 33554432).toNatBits = 2 := by decide +kernel
#print axioms case_0033
theorem case_0034 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero false 3 33554432).toNatBits = 1 := by decide +kernel
#print axioms case_0034
theorem case_0035 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up false 3 33554432).toNatBits = 2 := by decide +kernel
#print axioms case_0035
theorem case_0036 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down false 3 33554432).toNatBits = 1 := by decide +kernel
#print axioms case_0036
theorem case_0037 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest true 3 33554432).toNatBits = 32770 := by decide +kernel
#print axioms case_0037
theorem case_0038 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero true 3 33554432).toNatBits = 32769 := by decide +kernel
#print axioms case_0038
theorem case_0039 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up true 3 33554432).toNatBits = 32769 := by decide +kernel
#print axioms case_0039
theorem case_0040 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down true 3 33554432).toNatBits = 32770 := by decide +kernel
#print axioms case_0040
theorem case_0041 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest false 1 8388608).toNatBits = 2 := by decide +kernel
#print axioms case_0041
theorem case_0042 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero false 1 8388608).toNatBits = 2 := by decide +kernel
#print axioms case_0042
theorem case_0043 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up false 1 8388608).toNatBits = 2 := by decide +kernel
#print axioms case_0043
theorem case_0044 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down false 1 8388608).toNatBits = 2 := by decide +kernel
#print axioms case_0044
theorem case_0045 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest true 1 8388608).toNatBits = 32770 := by decide +kernel
#print axioms case_0045
theorem case_0046 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero true 1 8388608).toNatBits = 32770 := by decide +kernel
#print axioms case_0046
theorem case_0047 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up true 1 8388608).toNatBits = 32770 := by decide +kernel
#print axioms case_0047
theorem case_0048 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down true 1 8388608).toNatBits = 32770 := by decide +kernel
#print axioms case_0048
theorem case_0049 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest false 2047 33554432).toNatBits = 1024 := by decide +kernel
#print axioms case_0049
theorem case_0050 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero false 2047 33554432).toNatBits = 1023 := by decide +kernel
#print axioms case_0050
theorem case_0051 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up false 2047 33554432).toNatBits = 1024 := by decide +kernel
#print axioms case_0051
theorem case_0052 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down false 2047 33554432).toNatBits = 1023 := by decide +kernel
#print axioms case_0052
theorem case_0053 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest true 2047 33554432).toNatBits = 33792 := by decide +kernel
#print axioms case_0053
theorem case_0054 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero true 2047 33554432).toNatBits = 33791 := by decide +kernel
#print axioms case_0054
theorem case_0055 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up true 2047 33554432).toNatBits = 33791 := by decide +kernel
#print axioms case_0055
theorem case_0056 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down true 2047 33554432).toNatBits = 33792 := by decide +kernel
#print axioms case_0056
theorem case_0057 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest false 1 16384).toNatBits = 1024 := by decide +kernel
#print axioms case_0057
theorem case_0058 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero false 1 16384).toNatBits = 1024 := by decide +kernel
#print axioms case_0058
theorem case_0059 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up false 1 16384).toNatBits = 1024 := by decide +kernel
#print axioms case_0059
theorem case_0060 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down false 1 16384).toNatBits = 1024 := by decide +kernel
#print axioms case_0060
theorem case_0061 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest true 1 16384).toNatBits = 33792 := by decide +kernel
#print axioms case_0061
theorem case_0062 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero true 1 16384).toNatBits = 33792 := by decide +kernel
#print axioms case_0062
theorem case_0063 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up true 1 16384).toNatBits = 33792 := by decide +kernel
#print axioms case_0063
theorem case_0064 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down true 1 16384).toNatBits = 33792 := by decide +kernel
#print axioms case_0064
theorem case_0065 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest false 1 3).toNatBits = 13653 := by decide +kernel
#print axioms case_0065
theorem case_0066 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero false 1 3).toNatBits = 13653 := by decide +kernel
#print axioms case_0066
theorem case_0067 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up false 1 3).toNatBits = 13654 := by decide +kernel
#print axioms case_0067
theorem case_0068 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down false 1 3).toNatBits = 13653 := by decide +kernel
#print axioms case_0068
theorem case_0069 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest true 1 3).toNatBits = 46421 := by decide +kernel
#print axioms case_0069
theorem case_0070 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero true 1 3).toNatBits = 46421 := by decide +kernel
#print axioms case_0070
theorem case_0071 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up true 1 3).toNatBits = 46421 := by decide +kernel
#print axioms case_0071
theorem case_0072 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down true 1 3).toNatBits = 46422 := by decide +kernel
#print axioms case_0072
theorem case_0073 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest false 1 1).toNatBits = 15360 := by decide +kernel
#print axioms case_0073
theorem case_0074 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero false 1 1).toNatBits = 15360 := by decide +kernel
#print axioms case_0074
theorem case_0075 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up false 1 1).toNatBits = 15360 := by decide +kernel
#print axioms case_0075
theorem case_0076 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down false 1 1).toNatBits = 15360 := by decide +kernel
#print axioms case_0076
theorem case_0077 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest true 1 1).toNatBits = 48128 := by decide +kernel
#print axioms case_0077
theorem case_0078 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero true 1 1).toNatBits = 48128 := by decide +kernel
#print axioms case_0078
theorem case_0079 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up true 1 1).toNatBits = 48128 := by decide +kernel
#print axioms case_0079
theorem case_0080 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down true 1 1).toNatBits = 48128 := by decide +kernel
#print axioms case_0080
theorem case_0081 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest false 2049 2048).toNatBits = 15360 := by decide +kernel
#print axioms case_0081
theorem case_0082 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero false 2049 2048).toNatBits = 15360 := by decide +kernel
#print axioms case_0082
theorem case_0083 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up false 2049 2048).toNatBits = 15361 := by decide +kernel
#print axioms case_0083
theorem case_0084 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down false 2049 2048).toNatBits = 15360 := by decide +kernel
#print axioms case_0084
theorem case_0085 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest true 2049 2048).toNatBits = 48128 := by decide +kernel
#print axioms case_0085
theorem case_0086 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero true 2049 2048).toNatBits = 48128 := by decide +kernel
#print axioms case_0086
theorem case_0087 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up true 2049 2048).toNatBits = 48128 := by decide +kernel
#print axioms case_0087
theorem case_0088 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down true 2049 2048).toNatBits = 48129 := by decide +kernel
#print axioms case_0088
theorem case_0089 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest false 1025 1024).toNatBits = 15361 := by decide +kernel
#print axioms case_0089
theorem case_0090 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero false 1025 1024).toNatBits = 15361 := by decide +kernel
#print axioms case_0090
theorem case_0091 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up false 1025 1024).toNatBits = 15361 := by decide +kernel
#print axioms case_0091
theorem case_0092 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down false 1025 1024).toNatBits = 15361 := by decide +kernel
#print axioms case_0092
theorem case_0093 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest true 1025 1024).toNatBits = 48129 := by decide +kernel
#print axioms case_0093
theorem case_0094 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero true 1025 1024).toNatBits = 48129 := by decide +kernel
#print axioms case_0094
theorem case_0095 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up true 1025 1024).toNatBits = 48129 := by decide +kernel
#print axioms case_0095
theorem case_0096 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down true 1025 1024).toNatBits = 48129 := by decide +kernel
#print axioms case_0096
theorem case_0097 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest false 2051 2048).toNatBits = 15362 := by decide +kernel
#print axioms case_0097
theorem case_0098 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero false 2051 2048).toNatBits = 15361 := by decide +kernel
#print axioms case_0098
theorem case_0099 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up false 2051 2048).toNatBits = 15362 := by decide +kernel
#print axioms case_0099
theorem case_0100 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down false 2051 2048).toNatBits = 15361 := by decide +kernel
#print axioms case_0100
theorem case_0101 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest true 2051 2048).toNatBits = 48130 := by decide +kernel
#print axioms case_0101
theorem case_0102 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero true 2051 2048).toNatBits = 48129 := by decide +kernel
#print axioms case_0102
theorem case_0103 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up true 2051 2048).toNatBits = 48129 := by decide +kernel
#print axioms case_0103
theorem case_0104 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down true 2051 2048).toNatBits = 48130 := by decide +kernel
#print axioms case_0104
theorem case_0105 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest false 4095 2048).toNatBits = 16384 := by decide +kernel
#print axioms case_0105
theorem case_0106 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero false 4095 2048).toNatBits = 16383 := by decide +kernel
#print axioms case_0106
theorem case_0107 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up false 4095 2048).toNatBits = 16384 := by decide +kernel
#print axioms case_0107
theorem case_0108 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down false 4095 2048).toNatBits = 16383 := by decide +kernel
#print axioms case_0108
theorem case_0109 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest true 4095 2048).toNatBits = 49152 := by decide +kernel
#print axioms case_0109
theorem case_0110 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero true 4095 2048).toNatBits = 49151 := by decide +kernel
#print axioms case_0110
theorem case_0111 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up true 4095 2048).toNatBits = 49151 := by decide +kernel
#print axioms case_0111
theorem case_0112 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down true 4095 2048).toNatBits = 49152 := by decide +kernel
#print axioms case_0112
theorem case_0113 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest false 2 1).toNatBits = 16384 := by decide +kernel
#print axioms case_0113
theorem case_0114 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero false 2 1).toNatBits = 16384 := by decide +kernel
#print axioms case_0114
theorem case_0115 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up false 2 1).toNatBits = 16384 := by decide +kernel
#print axioms case_0115
theorem case_0116 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down false 2 1).toNatBits = 16384 := by decide +kernel
#print axioms case_0116
theorem case_0117 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest true 2 1).toNatBits = 49152 := by decide +kernel
#print axioms case_0117
theorem case_0118 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero true 2 1).toNatBits = 49152 := by decide +kernel
#print axioms case_0118
theorem case_0119 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up true 2 1).toNatBits = 49152 := by decide +kernel
#print axioms case_0119
theorem case_0120 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down true 2 1).toNatBits = 49152 := by decide +kernel
#print axioms case_0120
theorem case_0121 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest false 65472 1).toNatBits = 31742 := by decide +kernel
#print axioms case_0121
theorem case_0122 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero false 65472 1).toNatBits = 31742 := by decide +kernel
#print axioms case_0122
theorem case_0123 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up false 65472 1).toNatBits = 31742 := by decide +kernel
#print axioms case_0123
theorem case_0124 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down false 65472 1).toNatBits = 31742 := by decide +kernel
#print axioms case_0124
theorem case_0125 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest true 65472 1).toNatBits = 64510 := by decide +kernel
#print axioms case_0125
theorem case_0126 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero true 65472 1).toNatBits = 64510 := by decide +kernel
#print axioms case_0126
theorem case_0127 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up true 65472 1).toNatBits = 64510 := by decide +kernel
#print axioms case_0127
theorem case_0128 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down true 65472 1).toNatBits = 64510 := by decide +kernel
#print axioms case_0128
theorem case_0129 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest false 65504 1).toNatBits = 31743 := by decide +kernel
#print axioms case_0129
theorem case_0130 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero false 65504 1).toNatBits = 31743 := by decide +kernel
#print axioms case_0130
theorem case_0131 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up false 65504 1).toNatBits = 31743 := by decide +kernel
#print axioms case_0131
theorem case_0132 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down false 65504 1).toNatBits = 31743 := by decide +kernel
#print axioms case_0132
theorem case_0133 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest true 65504 1).toNatBits = 64511 := by decide +kernel
#print axioms case_0133
theorem case_0134 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero true 65504 1).toNatBits = 64511 := by decide +kernel
#print axioms case_0134
theorem case_0135 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up true 65504 1).toNatBits = 64511 := by decide +kernel
#print axioms case_0135
theorem case_0136 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down true 65504 1).toNatBits = 64511 := by decide +kernel
#print axioms case_0136
theorem case_0137 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest false 65512 1).toNatBits = 31743 := by decide +kernel
#print axioms case_0137
theorem case_0138 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero false 65512 1).toNatBits = 31743 := by decide +kernel
#print axioms case_0138
theorem case_0139 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up false 65512 1).toNatBits = 31744 := by decide +kernel
#print axioms case_0139
theorem case_0140 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down false 65512 1).toNatBits = 31743 := by decide +kernel
#print axioms case_0140
theorem case_0141 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest true 65512 1).toNatBits = 64511 := by decide +kernel
#print axioms case_0141
theorem case_0142 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero true 65512 1).toNatBits = 64511 := by decide +kernel
#print axioms case_0142
theorem case_0143 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up true 65512 1).toNatBits = 64511 := by decide +kernel
#print axioms case_0143
theorem case_0144 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down true 65512 1).toNatBits = 64512 := by decide +kernel
#print axioms case_0144
theorem case_0145 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest false 65520 1).toNatBits = 31744 := by decide +kernel
#print axioms case_0145
theorem case_0146 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero false 65520 1).toNatBits = 31743 := by decide +kernel
#print axioms case_0146
theorem case_0147 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up false 65520 1).toNatBits = 31744 := by decide +kernel
#print axioms case_0147
theorem case_0148 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down false 65520 1).toNatBits = 31743 := by decide +kernel
#print axioms case_0148
theorem case_0149 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest true 65520 1).toNatBits = 64512 := by decide +kernel
#print axioms case_0149
theorem case_0150 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero true 65520 1).toNatBits = 64511 := by decide +kernel
#print axioms case_0150
theorem case_0151 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up true 65520 1).toNatBits = 64511 := by decide +kernel
#print axioms case_0151
theorem case_0152 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down true 65520 1).toNatBits = 64512 := by decide +kernel
#print axioms case_0152
theorem case_0153 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest false 65536 1).toNatBits = 31744 := by decide +kernel
#print axioms case_0153
theorem case_0154 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero false 65536 1).toNatBits = 31743 := by decide +kernel
#print axioms case_0154
theorem case_0155 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up false 65536 1).toNatBits = 31744 := by decide +kernel
#print axioms case_0155
theorem case_0156 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down false 65536 1).toNatBits = 31743 := by decide +kernel
#print axioms case_0156
theorem case_0157 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest true 65536 1).toNatBits = 64512 := by decide +kernel
#print axioms case_0157
theorem case_0158 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero true 65536 1).toNatBits = 64511 := by decide +kernel
#print axioms case_0158
theorem case_0159 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up true 65536 1).toNatBits = 64511 := by decide +kernel
#print axioms case_0159
theorem case_0160 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down true 65536 1).toNatBits = 64512 := by decide +kernel
#print axioms case_0160
theorem case_0161 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest false 131008 1).toNatBits = 31744 := by decide +kernel
#print axioms case_0161
theorem case_0162 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero false 131008 1).toNatBits = 31743 := by decide +kernel
#print axioms case_0162
theorem case_0163 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up false 131008 1).toNatBits = 31744 := by decide +kernel
#print axioms case_0163
theorem case_0164 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down false 131008 1).toNatBits = 31743 := by decide +kernel
#print axioms case_0164
theorem case_0165 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .nearest true 131008 1).toNatBits = 64512 := by decide +kernel
#print axioms case_0165
theorem case_0166 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .towardZero true 131008 1).toNatBits = 64511 := by decide +kernel
#print axioms case_0166
theorem case_0167 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .up true 131008 1).toNatBits = 64511 := by decide +kernel
#print axioms case_0167
theorem case_0168 : (Model.Internal.Directed.roundRat FloatFormat.binary16 .down true 131008 1).toNatBits = 64512 := by decide +kernel
#print axioms case_0168
theorem case_0169 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest false 0 1).toNatBits = 0 := by decide +kernel
#print axioms case_0169
theorem case_0170 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero false 0 1).toNatBits = 0 := by decide +kernel
#print axioms case_0170
theorem case_0171 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up false 0 1).toNatBits = 0 := by decide +kernel
#print axioms case_0171
theorem case_0172 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down false 0 1).toNatBits = 0 := by decide +kernel
#print axioms case_0172
theorem case_0173 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest true 0 1).toNatBits = 2147483648 := by decide +kernel
#print axioms case_0173
theorem case_0174 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero true 0 1).toNatBits = 2147483648 := by decide +kernel
#print axioms case_0174
theorem case_0175 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up true 0 1).toNatBits = 2147483648 := by decide +kernel
#print axioms case_0175
theorem case_0176 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down true 0 1).toNatBits = 2147483648 := by decide +kernel
#print axioms case_0176
theorem case_0177 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest false 1 2854495385411919762116571938898990272765493248).toNatBits = 0 := by decide +kernel
#print axioms case_0177
theorem case_0178 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero false 1 2854495385411919762116571938898990272765493248).toNatBits = 0 := by decide +kernel
#print axioms case_0178
theorem case_0179 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up false 1 2854495385411919762116571938898990272765493248).toNatBits = 1 := by decide +kernel
#print axioms case_0179
theorem case_0180 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down false 1 2854495385411919762116571938898990272765493248).toNatBits = 0 := by decide +kernel
#print axioms case_0180
theorem case_0181 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest true 1 2854495385411919762116571938898990272765493248).toNatBits = 2147483648 := by decide +kernel
#print axioms case_0181
theorem case_0182 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero true 1 2854495385411919762116571938898990272765493248).toNatBits = 2147483648 := by decide +kernel
#print axioms case_0182
theorem case_0183 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up true 1 2854495385411919762116571938898990272765493248).toNatBits = 2147483648 := by decide +kernel
#print axioms case_0183
theorem case_0184 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down true 1 2854495385411919762116571938898990272765493248).toNatBits = 2147483649 := by decide +kernel
#print axioms case_0184
theorem case_0185 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest false 1 1427247692705959881058285969449495136382746624).toNatBits = 0 := by decide +kernel
#print axioms case_0185
theorem case_0186 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero false 1 1427247692705959881058285969449495136382746624).toNatBits = 0 := by decide +kernel
#print axioms case_0186
theorem case_0187 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up false 1 1427247692705959881058285969449495136382746624).toNatBits = 1 := by decide +kernel
#print axioms case_0187
theorem case_0188 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down false 1 1427247692705959881058285969449495136382746624).toNatBits = 0 := by decide +kernel
#print axioms case_0188
theorem case_0189 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest true 1 1427247692705959881058285969449495136382746624).toNatBits = 2147483648 := by decide +kernel
#print axioms case_0189
theorem case_0190 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero true 1 1427247692705959881058285969449495136382746624).toNatBits = 2147483648 := by decide +kernel
#print axioms case_0190
theorem case_0191 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up true 1 1427247692705959881058285969449495136382746624).toNatBits = 2147483648 := by decide +kernel
#print axioms case_0191
theorem case_0192 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down true 1 1427247692705959881058285969449495136382746624).toNatBits = 2147483649 := by decide +kernel
#print axioms case_0192
theorem case_0193 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest false 1 713623846352979940529142984724747568191373312).toNatBits = 1 := by decide +kernel
#print axioms case_0193
theorem case_0194 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero false 1 713623846352979940529142984724747568191373312).toNatBits = 1 := by decide +kernel
#print axioms case_0194
theorem case_0195 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up false 1 713623846352979940529142984724747568191373312).toNatBits = 1 := by decide +kernel
#print axioms case_0195
theorem case_0196 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down false 1 713623846352979940529142984724747568191373312).toNatBits = 1 := by decide +kernel
#print axioms case_0196
theorem case_0197 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest true 1 713623846352979940529142984724747568191373312).toNatBits = 2147483649 := by decide +kernel
#print axioms case_0197
theorem case_0198 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero true 1 713623846352979940529142984724747568191373312).toNatBits = 2147483649 := by decide +kernel
#print axioms case_0198
theorem case_0199 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up true 1 713623846352979940529142984724747568191373312).toNatBits = 2147483649 := by decide +kernel
#print axioms case_0199
theorem case_0200 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down true 1 713623846352979940529142984724747568191373312).toNatBits = 2147483649 := by decide +kernel
#print axioms case_0200
theorem case_0201 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest false 3 1427247692705959881058285969449495136382746624).toNatBits = 2 := by decide +kernel
#print axioms case_0201
theorem case_0202 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero false 3 1427247692705959881058285969449495136382746624).toNatBits = 1 := by decide +kernel
#print axioms case_0202
theorem case_0203 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up false 3 1427247692705959881058285969449495136382746624).toNatBits = 2 := by decide +kernel
#print axioms case_0203
theorem case_0204 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down false 3 1427247692705959881058285969449495136382746624).toNatBits = 1 := by decide +kernel
#print axioms case_0204
theorem case_0205 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest true 3 1427247692705959881058285969449495136382746624).toNatBits = 2147483650 := by decide +kernel
#print axioms case_0205
theorem case_0206 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero true 3 1427247692705959881058285969449495136382746624).toNatBits = 2147483649 := by decide +kernel
#print axioms case_0206
theorem case_0207 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up true 3 1427247692705959881058285969449495136382746624).toNatBits = 2147483649 := by decide +kernel
#print axioms case_0207
theorem case_0208 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down true 3 1427247692705959881058285969449495136382746624).toNatBits = 2147483650 := by decide +kernel
#print axioms case_0208
theorem case_0209 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest false 1 356811923176489970264571492362373784095686656).toNatBits = 2 := by decide +kernel
#print axioms case_0209
theorem case_0210 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero false 1 356811923176489970264571492362373784095686656).toNatBits = 2 := by decide +kernel
#print axioms case_0210
theorem case_0211 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up false 1 356811923176489970264571492362373784095686656).toNatBits = 2 := by decide +kernel
#print axioms case_0211
theorem case_0212 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down false 1 356811923176489970264571492362373784095686656).toNatBits = 2 := by decide +kernel
#print axioms case_0212
theorem case_0213 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest true 1 356811923176489970264571492362373784095686656).toNatBits = 2147483650 := by decide +kernel
#print axioms case_0213
theorem case_0214 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero true 1 356811923176489970264571492362373784095686656).toNatBits = 2147483650 := by decide +kernel
#print axioms case_0214
theorem case_0215 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up true 1 356811923176489970264571492362373784095686656).toNatBits = 2147483650 := by decide +kernel
#print axioms case_0215
theorem case_0216 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down true 1 356811923176489970264571492362373784095686656).toNatBits = 2147483650 := by decide +kernel
#print axioms case_0216
theorem case_0217 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest false 16777215 1427247692705959881058285969449495136382746624).toNatBits = 8388608 := by decide +kernel
#print axioms case_0217
theorem case_0218 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero false 16777215 1427247692705959881058285969449495136382746624).toNatBits = 8388607 := by decide +kernel
#print axioms case_0218
theorem case_0219 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up false 16777215 1427247692705959881058285969449495136382746624).toNatBits = 8388608 := by decide +kernel
#print axioms case_0219
theorem case_0220 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down false 16777215 1427247692705959881058285969449495136382746624).toNatBits = 8388607 := by decide +kernel
#print axioms case_0220
theorem case_0221 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest true 16777215 1427247692705959881058285969449495136382746624).toNatBits = 2155872256 := by decide +kernel
#print axioms case_0221
theorem case_0222 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero true 16777215 1427247692705959881058285969449495136382746624).toNatBits = 2155872255 := by decide +kernel
#print axioms case_0222
theorem case_0223 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up true 16777215 1427247692705959881058285969449495136382746624).toNatBits = 2155872255 := by decide +kernel
#print axioms case_0223
theorem case_0224 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down true 16777215 1427247692705959881058285969449495136382746624).toNatBits = 2155872256 := by decide +kernel
#print axioms case_0224
theorem case_0225 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest false 1 85070591730234615865843651857942052864).toNatBits = 8388608 := by decide +kernel
#print axioms case_0225
theorem case_0226 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero false 1 85070591730234615865843651857942052864).toNatBits = 8388608 := by decide +kernel
#print axioms case_0226
theorem case_0227 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up false 1 85070591730234615865843651857942052864).toNatBits = 8388608 := by decide +kernel
#print axioms case_0227
theorem case_0228 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down false 1 85070591730234615865843651857942052864).toNatBits = 8388608 := by decide +kernel
#print axioms case_0228
theorem case_0229 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest true 1 85070591730234615865843651857942052864).toNatBits = 2155872256 := by decide +kernel
#print axioms case_0229
theorem case_0230 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero true 1 85070591730234615865843651857942052864).toNatBits = 2155872256 := by decide +kernel
#print axioms case_0230
theorem case_0231 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up true 1 85070591730234615865843651857942052864).toNatBits = 2155872256 := by decide +kernel
#print axioms case_0231
theorem case_0232 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down true 1 85070591730234615865843651857942052864).toNatBits = 2155872256 := by decide +kernel
#print axioms case_0232
theorem case_0233 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest false 1 3).toNatBits = 1051372203 := by decide +kernel
#print axioms case_0233
theorem case_0234 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero false 1 3).toNatBits = 1051372202 := by decide +kernel
#print axioms case_0234
theorem case_0235 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up false 1 3).toNatBits = 1051372203 := by decide +kernel
#print axioms case_0235
theorem case_0236 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down false 1 3).toNatBits = 1051372202 := by decide +kernel
#print axioms case_0236
theorem case_0237 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest true 1 3).toNatBits = 3198855851 := by decide +kernel
#print axioms case_0237
theorem case_0238 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero true 1 3).toNatBits = 3198855850 := by decide +kernel
#print axioms case_0238
theorem case_0239 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up true 1 3).toNatBits = 3198855850 := by decide +kernel
#print axioms case_0239
theorem case_0240 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down true 1 3).toNatBits = 3198855851 := by decide +kernel
#print axioms case_0240
theorem case_0241 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest false 1 1).toNatBits = 1065353216 := by decide +kernel
#print axioms case_0241
theorem case_0242 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero false 1 1).toNatBits = 1065353216 := by decide +kernel
#print axioms case_0242
theorem case_0243 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up false 1 1).toNatBits = 1065353216 := by decide +kernel
#print axioms case_0243
theorem case_0244 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down false 1 1).toNatBits = 1065353216 := by decide +kernel
#print axioms case_0244
theorem case_0245 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest true 1 1).toNatBits = 3212836864 := by decide +kernel
#print axioms case_0245
theorem case_0246 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero true 1 1).toNatBits = 3212836864 := by decide +kernel
#print axioms case_0246
theorem case_0247 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up true 1 1).toNatBits = 3212836864 := by decide +kernel
#print axioms case_0247
theorem case_0248 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down true 1 1).toNatBits = 3212836864 := by decide +kernel
#print axioms case_0248
theorem case_0249 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest false 16777217 16777216).toNatBits = 1065353216 := by decide +kernel
#print axioms case_0249
theorem case_0250 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero false 16777217 16777216).toNatBits = 1065353216 := by decide +kernel
#print axioms case_0250
theorem case_0251 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up false 16777217 16777216).toNatBits = 1065353217 := by decide +kernel
#print axioms case_0251
theorem case_0252 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down false 16777217 16777216).toNatBits = 1065353216 := by decide +kernel
#print axioms case_0252
theorem case_0253 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest true 16777217 16777216).toNatBits = 3212836864 := by decide +kernel
#print axioms case_0253
theorem case_0254 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero true 16777217 16777216).toNatBits = 3212836864 := by decide +kernel
#print axioms case_0254
theorem case_0255 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up true 16777217 16777216).toNatBits = 3212836864 := by decide +kernel
#print axioms case_0255
theorem case_0256 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down true 16777217 16777216).toNatBits = 3212836865 := by decide +kernel
#print axioms case_0256
theorem case_0257 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest false 8388609 8388608).toNatBits = 1065353217 := by decide +kernel
#print axioms case_0257
theorem case_0258 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero false 8388609 8388608).toNatBits = 1065353217 := by decide +kernel
#print axioms case_0258
theorem case_0259 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up false 8388609 8388608).toNatBits = 1065353217 := by decide +kernel
#print axioms case_0259
theorem case_0260 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down false 8388609 8388608).toNatBits = 1065353217 := by decide +kernel
#print axioms case_0260
theorem case_0261 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest true 8388609 8388608).toNatBits = 3212836865 := by decide +kernel
#print axioms case_0261
theorem case_0262 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero true 8388609 8388608).toNatBits = 3212836865 := by decide +kernel
#print axioms case_0262
theorem case_0263 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up true 8388609 8388608).toNatBits = 3212836865 := by decide +kernel
#print axioms case_0263
theorem case_0264 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down true 8388609 8388608).toNatBits = 3212836865 := by decide +kernel
#print axioms case_0264
theorem case_0265 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest false 16777219 16777216).toNatBits = 1065353218 := by decide +kernel
#print axioms case_0265
theorem case_0266 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero false 16777219 16777216).toNatBits = 1065353217 := by decide +kernel
#print axioms case_0266
theorem case_0267 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up false 16777219 16777216).toNatBits = 1065353218 := by decide +kernel
#print axioms case_0267
theorem case_0268 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down false 16777219 16777216).toNatBits = 1065353217 := by decide +kernel
#print axioms case_0268
theorem case_0269 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest true 16777219 16777216).toNatBits = 3212836866 := by decide +kernel
#print axioms case_0269
theorem case_0270 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero true 16777219 16777216).toNatBits = 3212836865 := by decide +kernel
#print axioms case_0270
theorem case_0271 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up true 16777219 16777216).toNatBits = 3212836865 := by decide +kernel
#print axioms case_0271
theorem case_0272 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down true 16777219 16777216).toNatBits = 3212836866 := by decide +kernel
#print axioms case_0272
theorem case_0273 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest false 33554431 16777216).toNatBits = 1073741824 := by decide +kernel
#print axioms case_0273
theorem case_0274 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero false 33554431 16777216).toNatBits = 1073741823 := by decide +kernel
#print axioms case_0274
theorem case_0275 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up false 33554431 16777216).toNatBits = 1073741824 := by decide +kernel
#print axioms case_0275
theorem case_0276 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down false 33554431 16777216).toNatBits = 1073741823 := by decide +kernel
#print axioms case_0276
theorem case_0277 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest true 33554431 16777216).toNatBits = 3221225472 := by decide +kernel
#print axioms case_0277
theorem case_0278 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero true 33554431 16777216).toNatBits = 3221225471 := by decide +kernel
#print axioms case_0278
theorem case_0279 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up true 33554431 16777216).toNatBits = 3221225471 := by decide +kernel
#print axioms case_0279
theorem case_0280 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down true 33554431 16777216).toNatBits = 3221225472 := by decide +kernel
#print axioms case_0280
theorem case_0281 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest false 2 1).toNatBits = 1073741824 := by decide +kernel
#print axioms case_0281
theorem case_0282 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero false 2 1).toNatBits = 1073741824 := by decide +kernel
#print axioms case_0282
theorem case_0283 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up false 2 1).toNatBits = 1073741824 := by decide +kernel
#print axioms case_0283
theorem case_0284 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down false 2 1).toNatBits = 1073741824 := by decide +kernel
#print axioms case_0284
theorem case_0285 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest true 2 1).toNatBits = 3221225472 := by decide +kernel
#print axioms case_0285
theorem case_0286 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero true 2 1).toNatBits = 3221225472 := by decide +kernel
#print axioms case_0286
theorem case_0287 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up true 2 1).toNatBits = 3221225472 := by decide +kernel
#print axioms case_0287
theorem case_0288 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down true 2 1).toNatBits = 3221225472 := by decide +kernel
#print axioms case_0288
theorem case_0289 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest false 340282326356119256160033759537265639424 1).toNatBits = 2139095038 := by decide +kernel
#print axioms case_0289
theorem case_0290 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero false 340282326356119256160033759537265639424 1).toNatBits = 2139095038 := by decide +kernel
#print axioms case_0290
theorem case_0291 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up false 340282326356119256160033759537265639424 1).toNatBits = 2139095038 := by decide +kernel
#print axioms case_0291
theorem case_0292 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down false 340282326356119256160033759537265639424 1).toNatBits = 2139095038 := by decide +kernel
#print axioms case_0292
theorem case_0293 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest true 340282326356119256160033759537265639424 1).toNatBits = 4286578686 := by decide +kernel
#print axioms case_0293
theorem case_0294 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero true 340282326356119256160033759537265639424 1).toNatBits = 4286578686 := by decide +kernel
#print axioms case_0294
theorem case_0295 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up true 340282326356119256160033759537265639424 1).toNatBits = 4286578686 := by decide +kernel
#print axioms case_0295
theorem case_0296 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down true 340282326356119256160033759537265639424 1).toNatBits = 4286578686 := by decide +kernel
#print axioms case_0296
theorem case_0297 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest false 340282346638528859811704183484516925440 1).toNatBits = 2139095039 := by decide +kernel
#print axioms case_0297
theorem case_0298 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero false 340282346638528859811704183484516925440 1).toNatBits = 2139095039 := by decide +kernel
#print axioms case_0298
theorem case_0299 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up false 340282346638528859811704183484516925440 1).toNatBits = 2139095039 := by decide +kernel
#print axioms case_0299
theorem case_0300 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down false 340282346638528859811704183484516925440 1).toNatBits = 2139095039 := by decide +kernel
#print axioms case_0300
theorem case_0301 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest true 340282346638528859811704183484516925440 1).toNatBits = 4286578687 := by decide +kernel
#print axioms case_0301
theorem case_0302 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero true 340282346638528859811704183484516925440 1).toNatBits = 4286578687 := by decide +kernel
#print axioms case_0302
theorem case_0303 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up true 340282346638528859811704183484516925440 1).toNatBits = 4286578687 := by decide +kernel
#print axioms case_0303
theorem case_0304 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down true 340282346638528859811704183484516925440 1).toNatBits = 4286578687 := by decide +kernel
#print axioms case_0304
theorem case_0305 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest false 340282351709131260724621789471329746944 1).toNatBits = 2139095039 := by decide +kernel
#print axioms case_0305
theorem case_0306 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero false 340282351709131260724621789471329746944 1).toNatBits = 2139095039 := by decide +kernel
#print axioms case_0306
theorem case_0307 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up false 340282351709131260724621789471329746944 1).toNatBits = 2139095040 := by decide +kernel
#print axioms case_0307
theorem case_0308 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down false 340282351709131260724621789471329746944 1).toNatBits = 2139095039 := by decide +kernel
#print axioms case_0308
theorem case_0309 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest true 340282351709131260724621789471329746944 1).toNatBits = 4286578687 := by decide +kernel
#print axioms case_0309
theorem case_0310 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero true 340282351709131260724621789471329746944 1).toNatBits = 4286578687 := by decide +kernel
#print axioms case_0310
theorem case_0311 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up true 340282351709131260724621789471329746944 1).toNatBits = 4286578687 := by decide +kernel
#print axioms case_0311
theorem case_0312 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down true 340282351709131260724621789471329746944 1).toNatBits = 4286578688 := by decide +kernel
#print axioms case_0312
theorem case_0313 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest false 340282356779733661637539395458142568448 1).toNatBits = 2139095040 := by decide +kernel
#print axioms case_0313
theorem case_0314 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero false 340282356779733661637539395458142568448 1).toNatBits = 2139095039 := by decide +kernel
#print axioms case_0314
theorem case_0315 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up false 340282356779733661637539395458142568448 1).toNatBits = 2139095040 := by decide +kernel
#print axioms case_0315
theorem case_0316 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down false 340282356779733661637539395458142568448 1).toNatBits = 2139095039 := by decide +kernel
#print axioms case_0316
theorem case_0317 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest true 340282356779733661637539395458142568448 1).toNatBits = 4286578688 := by decide +kernel
#print axioms case_0317
theorem case_0318 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero true 340282356779733661637539395458142568448 1).toNatBits = 4286578687 := by decide +kernel
#print axioms case_0318
theorem case_0319 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up true 340282356779733661637539395458142568448 1).toNatBits = 4286578687 := by decide +kernel
#print axioms case_0319
theorem case_0320 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down true 340282356779733661637539395458142568448 1).toNatBits = 4286578688 := by decide +kernel
#print axioms case_0320
theorem case_0321 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest false 340282366920938463463374607431768211456 1).toNatBits = 2139095040 := by decide +kernel
#print axioms case_0321
theorem case_0322 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero false 340282366920938463463374607431768211456 1).toNatBits = 2139095039 := by decide +kernel
#print axioms case_0322
theorem case_0323 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up false 340282366920938463463374607431768211456 1).toNatBits = 2139095040 := by decide +kernel
#print axioms case_0323
theorem case_0324 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down false 340282366920938463463374607431768211456 1).toNatBits = 2139095039 := by decide +kernel
#print axioms case_0324
theorem case_0325 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest true 340282366920938463463374607431768211456 1).toNatBits = 4286578688 := by decide +kernel
#print axioms case_0325
theorem case_0326 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero true 340282366920938463463374607431768211456 1).toNatBits = 4286578687 := by decide +kernel
#print axioms case_0326
theorem case_0327 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up true 340282366920938463463374607431768211456 1).toNatBits = 4286578687 := by decide +kernel
#print axioms case_0327
theorem case_0328 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down true 340282366920938463463374607431768211456 1).toNatBits = 4286578688 := by decide +kernel
#print axioms case_0328
theorem case_0329 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest false 680564693277057719623408366969033850880 1).toNatBits = 2139095040 := by decide +kernel
#print axioms case_0329
theorem case_0330 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero false 680564693277057719623408366969033850880 1).toNatBits = 2139095039 := by decide +kernel
#print axioms case_0330
theorem case_0331 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up false 680564693277057719623408366969033850880 1).toNatBits = 2139095040 := by decide +kernel
#print axioms case_0331
theorem case_0332 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down false 680564693277057719623408366969033850880 1).toNatBits = 2139095039 := by decide +kernel
#print axioms case_0332
theorem case_0333 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .nearest true 680564693277057719623408366969033850880 1).toNatBits = 4286578688 := by decide +kernel
#print axioms case_0333
theorem case_0334 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .towardZero true 680564693277057719623408366969033850880 1).toNatBits = 4286578687 := by decide +kernel
#print axioms case_0334
theorem case_0335 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .up true 680564693277057719623408366969033850880 1).toNatBits = 4286578687 := by decide +kernel
#print axioms case_0335
theorem case_0336 : (Model.Internal.Directed.roundRat FloatFormat.binary32 .down true 680564693277057719623408366969033850880 1).toNatBits = 4286578688 := by decide +kernel
#print axioms case_0336
theorem case_0337 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest false 0 1).toNatBits = 0 := by decide +kernel
#print axioms case_0337
theorem case_0338 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero false 0 1).toNatBits = 0 := by decide +kernel
#print axioms case_0338
theorem case_0339 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up false 0 1).toNatBits = 0 := by decide +kernel
#print axioms case_0339
theorem case_0340 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down false 0 1).toNatBits = 0 := by decide +kernel
#print axioms case_0340
theorem case_0341 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest true 0 1).toNatBits = 9223372036854775808 := by decide +kernel
#print axioms case_0341
theorem case_0342 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero true 0 1).toNatBits = 9223372036854775808 := by decide +kernel
#print axioms case_0342
theorem case_0343 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up true 0 1).toNatBits = 9223372036854775808 := by decide +kernel
#print axioms case_0343
theorem case_0344 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down true 0 1).toNatBits = 9223372036854775808 := by decide +kernel
#print axioms case_0344
theorem case_0345 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest false 1 809609013229242473409981386875669228198226599056568473427605432109721358271981387567841534805748497980748311457267247645559234949543173907468053599762954039686069697106265445457867630968372865364959070713890980274248029933698770794472413422596638225363240226049435078209333658460922010128745310034584025053230830964373979136).toNatBits = 0 := by decide +kernel
#print axioms case_0345
theorem case_0346 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero false 1 809609013229242473409981386875669228198226599056568473427605432109721358271981387567841534805748497980748311457267247645559234949543173907468053599762954039686069697106265445457867630968372865364959070713890980274248029933698770794472413422596638225363240226049435078209333658460922010128745310034584025053230830964373979136).toNatBits = 0 := by decide +kernel
#print axioms case_0346
theorem case_0347 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up false 1 809609013229242473409981386875669228198226599056568473427605432109721358271981387567841534805748497980748311457267247645559234949543173907468053599762954039686069697106265445457867630968372865364959070713890980274248029933698770794472413422596638225363240226049435078209333658460922010128745310034584025053230830964373979136).toNatBits = 1 := by decide +kernel
#print axioms case_0347
theorem case_0348 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down false 1 809609013229242473409981386875669228198226599056568473427605432109721358271981387567841534805748497980748311457267247645559234949543173907468053599762954039686069697106265445457867630968372865364959070713890980274248029933698770794472413422596638225363240226049435078209333658460922010128745310034584025053230830964373979136).toNatBits = 0 := by decide +kernel
#print axioms case_0348
theorem case_0349 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest true 1 809609013229242473409981386875669228198226599056568473427605432109721358271981387567841534805748497980748311457267247645559234949543173907468053599762954039686069697106265445457867630968372865364959070713890980274248029933698770794472413422596638225363240226049435078209333658460922010128745310034584025053230830964373979136).toNatBits = 9223372036854775808 := by decide +kernel
#print axioms case_0349
theorem case_0350 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero true 1 809609013229242473409981386875669228198226599056568473427605432109721358271981387567841534805748497980748311457267247645559234949543173907468053599762954039686069697106265445457867630968372865364959070713890980274248029933698770794472413422596638225363240226049435078209333658460922010128745310034584025053230830964373979136).toNatBits = 9223372036854775808 := by decide +kernel
#print axioms case_0350
theorem case_0351 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up true 1 809609013229242473409981386875669228198226599056568473427605432109721358271981387567841534805748497980748311457267247645559234949543173907468053599762954039686069697106265445457867630968372865364959070713890980274248029933698770794472413422596638225363240226049435078209333658460922010128745310034584025053230830964373979136).toNatBits = 9223372036854775808 := by decide +kernel
#print axioms case_0351
theorem case_0352 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down true 1 809609013229242473409981386875669228198226599056568473427605432109721358271981387567841534805748497980748311457267247645559234949543173907468053599762954039686069697106265445457867630968372865364959070713890980274248029933698770794472413422596638225363240226049435078209333658460922010128745310034584025053230830964373979136).toNatBits = 9223372036854775809 := by decide +kernel
#print axioms case_0352
theorem case_0353 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest false 1 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568).toNatBits = 0 := by decide +kernel
#print axioms case_0353
theorem case_0354 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero false 1 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568).toNatBits = 0 := by decide +kernel
#print axioms case_0354
theorem case_0355 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up false 1 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568).toNatBits = 1 := by decide +kernel
#print axioms case_0355
theorem case_0356 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down false 1 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568).toNatBits = 0 := by decide +kernel
#print axioms case_0356
theorem case_0357 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest true 1 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568).toNatBits = 9223372036854775808 := by decide +kernel
#print axioms case_0357
theorem case_0358 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero true 1 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568).toNatBits = 9223372036854775808 := by decide +kernel
#print axioms case_0358
theorem case_0359 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up true 1 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568).toNatBits = 9223372036854775808 := by decide +kernel
#print axioms case_0359
theorem case_0360 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down true 1 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568).toNatBits = 9223372036854775809 := by decide +kernel
#print axioms case_0360
theorem case_0361 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest false 1 202402253307310618352495346718917307049556649764142118356901358027430339567995346891960383701437124495187077864316811911389808737385793476867013399940738509921517424276566361364466907742093216341239767678472745068562007483424692698618103355649159556340810056512358769552333414615230502532186327508646006263307707741093494784).toNatBits = 1 := by decide +kernel
#print axioms case_0361
theorem case_0362 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero false 1 202402253307310618352495346718917307049556649764142118356901358027430339567995346891960383701437124495187077864316811911389808737385793476867013399940738509921517424276566361364466907742093216341239767678472745068562007483424692698618103355649159556340810056512358769552333414615230502532186327508646006263307707741093494784).toNatBits = 1 := by decide +kernel
#print axioms case_0362
theorem case_0363 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up false 1 202402253307310618352495346718917307049556649764142118356901358027430339567995346891960383701437124495187077864316811911389808737385793476867013399940738509921517424276566361364466907742093216341239767678472745068562007483424692698618103355649159556340810056512358769552333414615230502532186327508646006263307707741093494784).toNatBits = 1 := by decide +kernel
#print axioms case_0363
theorem case_0364 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down false 1 202402253307310618352495346718917307049556649764142118356901358027430339567995346891960383701437124495187077864316811911389808737385793476867013399940738509921517424276566361364466907742093216341239767678472745068562007483424692698618103355649159556340810056512358769552333414615230502532186327508646006263307707741093494784).toNatBits = 1 := by decide +kernel
#print axioms case_0364
theorem case_0365 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest true 1 202402253307310618352495346718917307049556649764142118356901358027430339567995346891960383701437124495187077864316811911389808737385793476867013399940738509921517424276566361364466907742093216341239767678472745068562007483424692698618103355649159556340810056512358769552333414615230502532186327508646006263307707741093494784).toNatBits = 9223372036854775809 := by decide +kernel
#print axioms case_0365
theorem case_0366 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero true 1 202402253307310618352495346718917307049556649764142118356901358027430339567995346891960383701437124495187077864316811911389808737385793476867013399940738509921517424276566361364466907742093216341239767678472745068562007483424692698618103355649159556340810056512358769552333414615230502532186327508646006263307707741093494784).toNatBits = 9223372036854775809 := by decide +kernel
#print axioms case_0366
theorem case_0367 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up true 1 202402253307310618352495346718917307049556649764142118356901358027430339567995346891960383701437124495187077864316811911389808737385793476867013399940738509921517424276566361364466907742093216341239767678472745068562007483424692698618103355649159556340810056512358769552333414615230502532186327508646006263307707741093494784).toNatBits = 9223372036854775809 := by decide +kernel
#print axioms case_0367
theorem case_0368 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down true 1 202402253307310618352495346718917307049556649764142118356901358027430339567995346891960383701437124495187077864316811911389808737385793476867013399940738509921517424276566361364466907742093216341239767678472745068562007483424692698618103355649159556340810056512358769552333414615230502532186327508646006263307707741093494784).toNatBits = 9223372036854775809 := by decide +kernel
#print axioms case_0368
theorem case_0369 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest false 3 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568).toNatBits = 2 := by decide +kernel
#print axioms case_0369
theorem case_0370 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero false 3 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568).toNatBits = 1 := by decide +kernel
#print axioms case_0370
theorem case_0371 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up false 3 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568).toNatBits = 2 := by decide +kernel
#print axioms case_0371
theorem case_0372 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down false 3 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568).toNatBits = 1 := by decide +kernel
#print axioms case_0372
theorem case_0373 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest true 3 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568).toNatBits = 9223372036854775810 := by decide +kernel
#print axioms case_0373
theorem case_0374 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero true 3 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568).toNatBits = 9223372036854775809 := by decide +kernel
#print axioms case_0374
theorem case_0375 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up true 3 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568).toNatBits = 9223372036854775809 := by decide +kernel
#print axioms case_0375
theorem case_0376 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down true 3 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568).toNatBits = 9223372036854775810 := by decide +kernel
#print axioms case_0376
theorem case_0377 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest false 1 101201126653655309176247673359458653524778324882071059178450679013715169783997673445980191850718562247593538932158405955694904368692896738433506699970369254960758712138283180682233453871046608170619883839236372534281003741712346349309051677824579778170405028256179384776166707307615251266093163754323003131653853870546747392).toNatBits = 2 := by decide +kernel
#print axioms case_0377
theorem case_0378 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero false 1 101201126653655309176247673359458653524778324882071059178450679013715169783997673445980191850718562247593538932158405955694904368692896738433506699970369254960758712138283180682233453871046608170619883839236372534281003741712346349309051677824579778170405028256179384776166707307615251266093163754323003131653853870546747392).toNatBits = 2 := by decide +kernel
#print axioms case_0378
theorem case_0379 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up false 1 101201126653655309176247673359458653524778324882071059178450679013715169783997673445980191850718562247593538932158405955694904368692896738433506699970369254960758712138283180682233453871046608170619883839236372534281003741712346349309051677824579778170405028256179384776166707307615251266093163754323003131653853870546747392).toNatBits = 2 := by decide +kernel
#print axioms case_0379
theorem case_0380 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down false 1 101201126653655309176247673359458653524778324882071059178450679013715169783997673445980191850718562247593538932158405955694904368692896738433506699970369254960758712138283180682233453871046608170619883839236372534281003741712346349309051677824579778170405028256179384776166707307615251266093163754323003131653853870546747392).toNatBits = 2 := by decide +kernel
#print axioms case_0380
theorem case_0381 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest true 1 101201126653655309176247673359458653524778324882071059178450679013715169783997673445980191850718562247593538932158405955694904368692896738433506699970369254960758712138283180682233453871046608170619883839236372534281003741712346349309051677824579778170405028256179384776166707307615251266093163754323003131653853870546747392).toNatBits = 9223372036854775810 := by decide +kernel
#print axioms case_0381
theorem case_0382 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero true 1 101201126653655309176247673359458653524778324882071059178450679013715169783997673445980191850718562247593538932158405955694904368692896738433506699970369254960758712138283180682233453871046608170619883839236372534281003741712346349309051677824579778170405028256179384776166707307615251266093163754323003131653853870546747392).toNatBits = 9223372036854775810 := by decide +kernel
#print axioms case_0382
theorem case_0383 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up true 1 101201126653655309176247673359458653524778324882071059178450679013715169783997673445980191850718562247593538932158405955694904368692896738433506699970369254960758712138283180682233453871046608170619883839236372534281003741712346349309051677824579778170405028256179384776166707307615251266093163754323003131653853870546747392).toNatBits = 9223372036854775810 := by decide +kernel
#print axioms case_0383
theorem case_0384 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down true 1 101201126653655309176247673359458653524778324882071059178450679013715169783997673445980191850718562247593538932158405955694904368692896738433506699970369254960758712138283180682233453871046608170619883839236372534281003741712346349309051677824579778170405028256179384776166707307615251266093163754323003131653853870546747392).toNatBits = 9223372036854775810 := by decide +kernel
#print axioms case_0384
theorem case_0385 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest false 9007199254740991 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568).toNatBits = 4503599627370496 := by decide +kernel
#print axioms case_0385
theorem case_0386 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero false 9007199254740991 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568).toNatBits = 4503599627370495 := by decide +kernel
#print axioms case_0386
theorem case_0387 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up false 9007199254740991 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568).toNatBits = 4503599627370496 := by decide +kernel
#print axioms case_0387
theorem case_0388 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down false 9007199254740991 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568).toNatBits = 4503599627370495 := by decide +kernel
#print axioms case_0388
theorem case_0389 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest true 9007199254740991 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568).toNatBits = 9227875636482146304 := by decide +kernel
#print axioms case_0389
theorem case_0390 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero true 9007199254740991 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568).toNatBits = 9227875636482146303 := by decide +kernel
#print axioms case_0390
theorem case_0391 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up true 9007199254740991 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568).toNatBits = 9227875636482146303 := by decide +kernel
#print axioms case_0391
theorem case_0392 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down true 9007199254740991 404804506614621236704990693437834614099113299528284236713802716054860679135990693783920767402874248990374155728633623822779617474771586953734026799881477019843034848553132722728933815484186432682479535356945490137124014966849385397236206711298319112681620113024717539104666829230461005064372655017292012526615415482186989568).toNatBits = 9227875636482146304 := by decide +kernel
#print axioms case_0392
theorem case_0393 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest false 1 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304).toNatBits = 4503599627370496 := by decide +kernel
#print axioms case_0393
theorem case_0394 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero false 1 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304).toNatBits = 4503599627370496 := by decide +kernel
#print axioms case_0394
theorem case_0395 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up false 1 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304).toNatBits = 4503599627370496 := by decide +kernel
#print axioms case_0395
theorem case_0396 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down false 1 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304).toNatBits = 4503599627370496 := by decide +kernel
#print axioms case_0396
theorem case_0397 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest true 1 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304).toNatBits = 9227875636482146304 := by decide +kernel
#print axioms case_0397
theorem case_0398 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero true 1 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304).toNatBits = 9227875636482146304 := by decide +kernel
#print axioms case_0398
theorem case_0399 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up true 1 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304).toNatBits = 9227875636482146304 := by decide +kernel
#print axioms case_0399
theorem case_0400 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down true 1 44942328371557897693232629769725618340449424473557664318357520289433168951375240783177119330601884005280028469967848339414697442203604155623211857659868531094441973356216371319075554900311523529863270738021251442209537670585615720368478277635206809290837627671146574559986811484619929076208839082406056034304).toNatBits = 9227875636482146304 := by decide +kernel
#print axioms case_0400
theorem case_0401 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest false 1 3).toNatBits = 4599676419421066581 := by decide +kernel
#print axioms case_0401
theorem case_0402 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero false 1 3).toNatBits = 4599676419421066581 := by decide +kernel
#print axioms case_0402
theorem case_0403 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up false 1 3).toNatBits = 4599676419421066582 := by decide +kernel
#print axioms case_0403
theorem case_0404 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down false 1 3).toNatBits = 4599676419421066581 := by decide +kernel
#print axioms case_0404
theorem case_0405 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest true 1 3).toNatBits = 13823048456275842389 := by decide +kernel
#print axioms case_0405
theorem case_0406 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero true 1 3).toNatBits = 13823048456275842389 := by decide +kernel
#print axioms case_0406
theorem case_0407 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up true 1 3).toNatBits = 13823048456275842389 := by decide +kernel
#print axioms case_0407
theorem case_0408 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down true 1 3).toNatBits = 13823048456275842390 := by decide +kernel
#print axioms case_0408
theorem case_0409 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest false 1 1).toNatBits = 4607182418800017408 := by decide +kernel
#print axioms case_0409
theorem case_0410 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero false 1 1).toNatBits = 4607182418800017408 := by decide +kernel
#print axioms case_0410
theorem case_0411 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up false 1 1).toNatBits = 4607182418800017408 := by decide +kernel
#print axioms case_0411
theorem case_0412 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down false 1 1).toNatBits = 4607182418800017408 := by decide +kernel
#print axioms case_0412
theorem case_0413 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest true 1 1).toNatBits = 13830554455654793216 := by decide +kernel
#print axioms case_0413
theorem case_0414 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero true 1 1).toNatBits = 13830554455654793216 := by decide +kernel
#print axioms case_0414
theorem case_0415 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up true 1 1).toNatBits = 13830554455654793216 := by decide +kernel
#print axioms case_0415
theorem case_0416 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down true 1 1).toNatBits = 13830554455654793216 := by decide +kernel
#print axioms case_0416
theorem case_0417 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest false 9007199254740993 9007199254740992).toNatBits = 4607182418800017408 := by decide +kernel
#print axioms case_0417
theorem case_0418 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero false 9007199254740993 9007199254740992).toNatBits = 4607182418800017408 := by decide +kernel
#print axioms case_0418
theorem case_0419 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up false 9007199254740993 9007199254740992).toNatBits = 4607182418800017409 := by decide +kernel
#print axioms case_0419
theorem case_0420 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down false 9007199254740993 9007199254740992).toNatBits = 4607182418800017408 := by decide +kernel
#print axioms case_0420
theorem case_0421 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest true 9007199254740993 9007199254740992).toNatBits = 13830554455654793216 := by decide +kernel
#print axioms case_0421
theorem case_0422 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero true 9007199254740993 9007199254740992).toNatBits = 13830554455654793216 := by decide +kernel
#print axioms case_0422
theorem case_0423 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up true 9007199254740993 9007199254740992).toNatBits = 13830554455654793216 := by decide +kernel
#print axioms case_0423
theorem case_0424 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down true 9007199254740993 9007199254740992).toNatBits = 13830554455654793217 := by decide +kernel
#print axioms case_0424
theorem case_0425 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest false 4503599627370497 4503599627370496).toNatBits = 4607182418800017409 := by decide +kernel
#print axioms case_0425
theorem case_0426 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero false 4503599627370497 4503599627370496).toNatBits = 4607182418800017409 := by decide +kernel
#print axioms case_0426
theorem case_0427 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up false 4503599627370497 4503599627370496).toNatBits = 4607182418800017409 := by decide +kernel
#print axioms case_0427
theorem case_0428 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down false 4503599627370497 4503599627370496).toNatBits = 4607182418800017409 := by decide +kernel
#print axioms case_0428
theorem case_0429 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest true 4503599627370497 4503599627370496).toNatBits = 13830554455654793217 := by decide +kernel
#print axioms case_0429
theorem case_0430 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero true 4503599627370497 4503599627370496).toNatBits = 13830554455654793217 := by decide +kernel
#print axioms case_0430
theorem case_0431 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up true 4503599627370497 4503599627370496).toNatBits = 13830554455654793217 := by decide +kernel
#print axioms case_0431
theorem case_0432 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down true 4503599627370497 4503599627370496).toNatBits = 13830554455654793217 := by decide +kernel
#print axioms case_0432
theorem case_0433 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest false 9007199254740995 9007199254740992).toNatBits = 4607182418800017410 := by decide +kernel
#print axioms case_0433
theorem case_0434 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero false 9007199254740995 9007199254740992).toNatBits = 4607182418800017409 := by decide +kernel
#print axioms case_0434
theorem case_0435 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up false 9007199254740995 9007199254740992).toNatBits = 4607182418800017410 := by decide +kernel
#print axioms case_0435
theorem case_0436 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down false 9007199254740995 9007199254740992).toNatBits = 4607182418800017409 := by decide +kernel
#print axioms case_0436
theorem case_0437 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest true 9007199254740995 9007199254740992).toNatBits = 13830554455654793218 := by decide +kernel
#print axioms case_0437
theorem case_0438 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero true 9007199254740995 9007199254740992).toNatBits = 13830554455654793217 := by decide +kernel
#print axioms case_0438
theorem case_0439 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up true 9007199254740995 9007199254740992).toNatBits = 13830554455654793217 := by decide +kernel
#print axioms case_0439
theorem case_0440 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down true 9007199254740995 9007199254740992).toNatBits = 13830554455654793218 := by decide +kernel
#print axioms case_0440
theorem case_0441 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest false 18014398509481983 9007199254740992).toNatBits = 4611686018427387904 := by decide +kernel
#print axioms case_0441
theorem case_0442 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero false 18014398509481983 9007199254740992).toNatBits = 4611686018427387903 := by decide +kernel
#print axioms case_0442
theorem case_0443 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up false 18014398509481983 9007199254740992).toNatBits = 4611686018427387904 := by decide +kernel
#print axioms case_0443
theorem case_0444 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down false 18014398509481983 9007199254740992).toNatBits = 4611686018427387903 := by decide +kernel
#print axioms case_0444
theorem case_0445 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest true 18014398509481983 9007199254740992).toNatBits = 13835058055282163712 := by decide +kernel
#print axioms case_0445
theorem case_0446 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero true 18014398509481983 9007199254740992).toNatBits = 13835058055282163711 := by decide +kernel
#print axioms case_0446
theorem case_0447 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up true 18014398509481983 9007199254740992).toNatBits = 13835058055282163711 := by decide +kernel
#print axioms case_0447
theorem case_0448 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down true 18014398509481983 9007199254740992).toNatBits = 13835058055282163712 := by decide +kernel
#print axioms case_0448
theorem case_0449 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest false 2 1).toNatBits = 4611686018427387904 := by decide +kernel
#print axioms case_0449
theorem case_0450 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero false 2 1).toNatBits = 4611686018427387904 := by decide +kernel
#print axioms case_0450
theorem case_0451 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up false 2 1).toNatBits = 4611686018427387904 := by decide +kernel
#print axioms case_0451
theorem case_0452 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down false 2 1).toNatBits = 4611686018427387904 := by decide +kernel
#print axioms case_0452
theorem case_0453 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest true 2 1).toNatBits = 13835058055282163712 := by decide +kernel
#print axioms case_0453
theorem case_0454 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero true 2 1).toNatBits = 13835058055282163712 := by decide +kernel
#print axioms case_0454
theorem case_0455 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up true 2 1).toNatBits = 13835058055282163712 := by decide +kernel
#print axioms case_0455
theorem case_0456 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down true 2 1).toNatBits = 13835058055282163712 := by decide +kernel
#print axioms case_0456
theorem case_0457 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest false 179769313486231550856124328384506240234343437157459335924404872448581845754556114388470639943126220321960804027157371570809852884964511743044087662767600909594331927728237078876188760579532563768698654064825262115771015791463983014857704008123419459386245141723703148097529108423358883457665451722744025579520 1).toNatBits = 9218868437227405310 := by decide +kernel
#print axioms case_0457
theorem case_0458 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero false 179769313486231550856124328384506240234343437157459335924404872448581845754556114388470639943126220321960804027157371570809852884964511743044087662767600909594331927728237078876188760579532563768698654064825262115771015791463983014857704008123419459386245141723703148097529108423358883457665451722744025579520 1).toNatBits = 9218868437227405310 := by decide +kernel
#print axioms case_0458
theorem case_0459 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up false 179769313486231550856124328384506240234343437157459335924404872448581845754556114388470639943126220321960804027157371570809852884964511743044087662767600909594331927728237078876188760579532563768698654064825262115771015791463983014857704008123419459386245141723703148097529108423358883457665451722744025579520 1).toNatBits = 9218868437227405310 := by decide +kernel
#print axioms case_0459
theorem case_0460 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down false 179769313486231550856124328384506240234343437157459335924404872448581845754556114388470639943126220321960804027157371570809852884964511743044087662767600909594331927728237078876188760579532563768698654064825262115771015791463983014857704008123419459386245141723703148097529108423358883457665451722744025579520 1).toNatBits = 9218868437227405310 := by decide +kernel
#print axioms case_0460
theorem case_0461 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest true 179769313486231550856124328384506240234343437157459335924404872448581845754556114388470639943126220321960804027157371570809852884964511743044087662767600909594331927728237078876188760579532563768698654064825262115771015791463983014857704008123419459386245141723703148097529108423358883457665451722744025579520 1).toNatBits = 18442240474082181118 := by decide +kernel
#print axioms case_0461
theorem case_0462 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero true 179769313486231550856124328384506240234343437157459335924404872448581845754556114388470639943126220321960804027157371570809852884964511743044087662767600909594331927728237078876188760579532563768698654064825262115771015791463983014857704008123419459386245141723703148097529108423358883457665451722744025579520 1).toNatBits = 18442240474082181118 := by decide +kernel
#print axioms case_0462
theorem case_0463 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up true 179769313486231550856124328384506240234343437157459335924404872448581845754556114388470639943126220321960804027157371570809852884964511743044087662767600909594331927728237078876188760579532563768698654064825262115771015791463983014857704008123419459386245141723703148097529108423358883457665451722744025579520 1).toNatBits = 18442240474082181118 := by decide +kernel
#print axioms case_0463
theorem case_0464 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down true 179769313486231550856124328384506240234343437157459335924404872448581845754556114388470639943126220321960804027157371570809852884964511743044087662767600909594331927728237078876188760579532563768698654064825262115771015791463983014857704008123419459386245141723703148097529108423358883457665451722744025579520 1).toNatBits = 18442240474082181118 := by decide +kernel
#print axioms case_0464
theorem case_0465 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest false 179769313486231570814527423731704356798070567525844996598917476803157260780028538760589558632766878171540458953514382464234321326889464182768467546703537516986049910576551282076245490090389328944075868508455133942304583236903222948165808559332123348274797826204144723168738177180919299881250404026184124858368 1).toNatBits = 9218868437227405311 := by decide +kernel
#print axioms case_0465
theorem case_0466 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero false 179769313486231570814527423731704356798070567525844996598917476803157260780028538760589558632766878171540458953514382464234321326889464182768467546703537516986049910576551282076245490090389328944075868508455133942304583236903222948165808559332123348274797826204144723168738177180919299881250404026184124858368 1).toNatBits = 9218868437227405311 := by decide +kernel
#print axioms case_0466
theorem case_0467 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up false 179769313486231570814527423731704356798070567525844996598917476803157260780028538760589558632766878171540458953514382464234321326889464182768467546703537516986049910576551282076245490090389328944075868508455133942304583236903222948165808559332123348274797826204144723168738177180919299881250404026184124858368 1).toNatBits = 9218868437227405311 := by decide +kernel
#print axioms case_0467
theorem case_0468 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down false 179769313486231570814527423731704356798070567525844996598917476803157260780028538760589558632766878171540458953514382464234321326889464182768467546703537516986049910576551282076245490090389328944075868508455133942304583236903222948165808559332123348274797826204144723168738177180919299881250404026184124858368 1).toNatBits = 9218868437227405311 := by decide +kernel
#print axioms case_0468
theorem case_0469 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest true 179769313486231570814527423731704356798070567525844996598917476803157260780028538760589558632766878171540458953514382464234321326889464182768467546703537516986049910576551282076245490090389328944075868508455133942304583236903222948165808559332123348274797826204144723168738177180919299881250404026184124858368 1).toNatBits = 18442240474082181119 := by decide +kernel
#print axioms case_0469
theorem case_0470 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero true 179769313486231570814527423731704356798070567525844996598917476803157260780028538760589558632766878171540458953514382464234321326889464182768467546703537516986049910576551282076245490090389328944075868508455133942304583236903222948165808559332123348274797826204144723168738177180919299881250404026184124858368 1).toNatBits = 18442240474082181119 := by decide +kernel
#print axioms case_0470
theorem case_0471 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up true 179769313486231570814527423731704356798070567525844996598917476803157260780028538760589558632766878171540458953514382464234321326889464182768467546703537516986049910576551282076245490090389328944075868508455133942304583236903222948165808559332123348274797826204144723168738177180919299881250404026184124858368 1).toNatBits = 18442240474082181119 := by decide +kernel
#print axioms case_0471
theorem case_0472 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down true 179769313486231570814527423731704356798070567525844996598917476803157260780028538760589558632766878171540458953514382464234321326889464182768467546703537516986049910576551282076245490090389328944075868508455133942304583236903222948165808559332123348274797826204144723168738177180919299881250404026184124858368 1).toNatBits = 18442240474082181119 := by decide +kernel
#print axioms case_0472
theorem case_0473 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest false 179769313486231575804128197568503885939002350117941411767545627891801114536396644853619288305177042633935372685103635187590438437370702292699562517687521668833979406288629832876259672468103520237920172119362601898937975098263032931492834697134299320496935997324255116936540444370309403987146642102044149678080 1).toNatBits = 9218868437227405311 := by decide +kernel
#print axioms case_0473
theorem case_0474 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero false 179769313486231575804128197568503885939002350117941411767545627891801114536396644853619288305177042633935372685103635187590438437370702292699562517687521668833979406288629832876259672468103520237920172119362601898937975098263032931492834697134299320496935997324255116936540444370309403987146642102044149678080 1).toNatBits = 9218868437227405311 := by decide +kernel
#print axioms case_0474
theorem case_0475 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up false 179769313486231575804128197568503885939002350117941411767545627891801114536396644853619288305177042633935372685103635187590438437370702292699562517687521668833979406288629832876259672468103520237920172119362601898937975098263032931492834697134299320496935997324255116936540444370309403987146642102044149678080 1).toNatBits = 9218868437227405312 := by decide +kernel
#print axioms case_0475
theorem case_0476 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down false 179769313486231575804128197568503885939002350117941411767545627891801114536396644853619288305177042633935372685103635187590438437370702292699562517687521668833979406288629832876259672468103520237920172119362601898937975098263032931492834697134299320496935997324255116936540444370309403987146642102044149678080 1).toNatBits = 9218868437227405311 := by decide +kernel
#print axioms case_0476
theorem case_0477 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest true 179769313486231575804128197568503885939002350117941411767545627891801114536396644853619288305177042633935372685103635187590438437370702292699562517687521668833979406288629832876259672468103520237920172119362601898937975098263032931492834697134299320496935997324255116936540444370309403987146642102044149678080 1).toNatBits = 18442240474082181119 := by decide +kernel
#print axioms case_0477
theorem case_0478 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero true 179769313486231575804128197568503885939002350117941411767545627891801114536396644853619288305177042633935372685103635187590438437370702292699562517687521668833979406288629832876259672468103520237920172119362601898937975098263032931492834697134299320496935997324255116936540444370309403987146642102044149678080 1).toNatBits = 18442240474082181119 := by decide +kernel
#print axioms case_0478
theorem case_0479 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up true 179769313486231575804128197568503885939002350117941411767545627891801114536396644853619288305177042633935372685103635187590438437370702292699562517687521668833979406288629832876259672468103520237920172119362601898937975098263032931492834697134299320496935997324255116936540444370309403987146642102044149678080 1).toNatBits = 18442240474082181119 := by decide +kernel
#print axioms case_0479
theorem case_0480 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down true 179769313486231575804128197568503885939002350117941411767545627891801114536396644853619288305177042633935372685103635187590438437370702292699562517687521668833979406288629832876259672468103520237920172119362601898937975098263032931492834697134299320496935997324255116936540444370309403987146642102044149678080 1).toNatBits = 18442240474082181120 := by decide +kernel
#print axioms case_0480
theorem case_0481 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest false 179769313486231580793728971405303415079934132710037826936173778980444968292764750946649017977587207096330286416692887910946555547851940402630657488671505820681908902000708383676273854845817711531764475730270069855571366959622842914819860834936475292719074168444365510704342711559699508093042880177904174497792 1).toNatBits = 9218868437227405312 := by decide +kernel
#print axioms case_0481
theorem case_0482 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero false 179769313486231580793728971405303415079934132710037826936173778980444968292764750946649017977587207096330286416692887910946555547851940402630657488671505820681908902000708383676273854845817711531764475730270069855571366959622842914819860834936475292719074168444365510704342711559699508093042880177904174497792 1).toNatBits = 9218868437227405311 := by decide +kernel
#print axioms case_0482
theorem case_0483 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up false 179769313486231580793728971405303415079934132710037826936173778980444968292764750946649017977587207096330286416692887910946555547851940402630657488671505820681908902000708383676273854845817711531764475730270069855571366959622842914819860834936475292719074168444365510704342711559699508093042880177904174497792 1).toNatBits = 9218868437227405312 := by decide +kernel
#print axioms case_0483
theorem case_0484 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down false 179769313486231580793728971405303415079934132710037826936173778980444968292764750946649017977587207096330286416692887910946555547851940402630657488671505820681908902000708383676273854845817711531764475730270069855571366959622842914819860834936475292719074168444365510704342711559699508093042880177904174497792 1).toNatBits = 9218868437227405311 := by decide +kernel
#print axioms case_0484
theorem case_0485 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest true 179769313486231580793728971405303415079934132710037826936173778980444968292764750946649017977587207096330286416692887910946555547851940402630657488671505820681908902000708383676273854845817711531764475730270069855571366959622842914819860834936475292719074168444365510704342711559699508093042880177904174497792 1).toNatBits = 18442240474082181120 := by decide +kernel
#print axioms case_0485
theorem case_0486 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero true 179769313486231580793728971405303415079934132710037826936173778980444968292764750946649017977587207096330286416692887910946555547851940402630657488671505820681908902000708383676273854845817711531764475730270069855571366959622842914819860834936475292719074168444365510704342711559699508093042880177904174497792 1).toNatBits = 18442240474082181119 := by decide +kernel
#print axioms case_0486
theorem case_0487 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up true 179769313486231580793728971405303415079934132710037826936173778980444968292764750946649017977587207096330286416692887910946555547851940402630657488671505820681908902000708383676273854845817711531764475730270069855571366959622842914819860834936475292719074168444365510704342711559699508093042880177904174497792 1).toNatBits = 18442240474082181119 := by decide +kernel
#print axioms case_0487
theorem case_0488 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down true 179769313486231580793728971405303415079934132710037826936173778980444968292764750946649017977587207096330286416692887910946555547851940402630657488671505820681908902000708383676273854845817711531764475730270069855571366959622842914819860834936475292719074168444365510704342711559699508093042880177904174497792 1).toNatBits = 18442240474082181120 := by decide +kernel
#print axioms case_0488
theorem case_0489 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest false 179769313486231590772930519078902473361797697894230657273430081157732675805500963132708477322407536021120113879871393357658789768814416622492847430639474124377767893424865485276302219601246094119453082952085005768838150682342462881473913110540827237163350510684586298239947245938479716304835356329624224137216 1).toNatBits = 9218868437227405312 := by decide +kernel
#print axioms case_0489
theorem case_0490 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero false 179769313486231590772930519078902473361797697894230657273430081157732675805500963132708477322407536021120113879871393357658789768814416622492847430639474124377767893424865485276302219601246094119453082952085005768838150682342462881473913110540827237163350510684586298239947245938479716304835356329624224137216 1).toNatBits = 9218868437227405311 := by decide +kernel
#print axioms case_0490
theorem case_0491 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up false 179769313486231590772930519078902473361797697894230657273430081157732675805500963132708477322407536021120113879871393357658789768814416622492847430639474124377767893424865485276302219601246094119453082952085005768838150682342462881473913110540827237163350510684586298239947245938479716304835356329624224137216 1).toNatBits = 9218868437227405312 := by decide +kernel
#print axioms case_0491
theorem case_0492 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down false 179769313486231590772930519078902473361797697894230657273430081157732675805500963132708477322407536021120113879871393357658789768814416622492847430639474124377767893424865485276302219601246094119453082952085005768838150682342462881473913110540827237163350510684586298239947245938479716304835356329624224137216 1).toNatBits = 9218868437227405311 := by decide +kernel
#print axioms case_0492
theorem case_0493 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest true 179769313486231590772930519078902473361797697894230657273430081157732675805500963132708477322407536021120113879871393357658789768814416622492847430639474124377767893424865485276302219601246094119453082952085005768838150682342462881473913110540827237163350510684586298239947245938479716304835356329624224137216 1).toNatBits = 18442240474082181120 := by decide +kernel
#print axioms case_0493
theorem case_0494 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero true 179769313486231590772930519078902473361797697894230657273430081157732675805500963132708477322407536021120113879871393357658789768814416622492847430639474124377767893424865485276302219601246094119453082952085005768838150682342462881473913110540827237163350510684586298239947245938479716304835356329624224137216 1).toNatBits = 18442240474082181119 := by decide +kernel
#print axioms case_0494
theorem case_0495 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up true 179769313486231590772930519078902473361797697894230657273430081157732675805500963132708477322407536021120113879871393357658789768814416622492847430639474124377767893424865485276302219601246094119453082952085005768838150682342462881473913110540827237163350510684586298239947245938479716304835356329624224137216 1).toNatBits = 18442240474082181119 := by decide +kernel
#print axioms case_0495
theorem case_0496 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down true 179769313486231590772930519078902473361797697894230657273430081157732675805500963132708477322407536021120113879871393357658789768814416622492847430639474124377767893424865485276302219601246094119453082952085005768838150682342462881473913110540827237163350510684586298239947245938479716304835356329624224137216 1).toNatBits = 18442240474082181120 := by decide +kernel
#print axioms case_0496
theorem case_0497 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest false 359538626972463141629054847463408713596141135051689993197834953606314521560057077521179117265533756343080917907028764928468642653778928365536935093407075033972099821153102564152490980180778657888151737016910267884609166473806445896331617118664246696549595652408289446337476354361838599762500808052368249716736 1).toNatBits = 9218868437227405312 := by decide +kernel
#print axioms case_0497
theorem case_0498 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero false 359538626972463141629054847463408713596141135051689993197834953606314521560057077521179117265533756343080917907028764928468642653778928365536935093407075033972099821153102564152490980180778657888151737016910267884609166473806445896331617118664246696549595652408289446337476354361838599762500808052368249716736 1).toNatBits = 9218868437227405311 := by decide +kernel
#print axioms case_0498
theorem case_0499 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up false 359538626972463141629054847463408713596141135051689993197834953606314521560057077521179117265533756343080917907028764928468642653778928365536935093407075033972099821153102564152490980180778657888151737016910267884609166473806445896331617118664246696549595652408289446337476354361838599762500808052368249716736 1).toNatBits = 9218868437227405312 := by decide +kernel
#print axioms case_0499
theorem case_0500 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down false 359538626972463141629054847463408713596141135051689993197834953606314521560057077521179117265533756343080917907028764928468642653778928365536935093407075033972099821153102564152490980180778657888151737016910267884609166473806445896331617118664246696549595652408289446337476354361838599762500808052368249716736 1).toNatBits = 9218868437227405311 := by decide +kernel
#print axioms case_0500
theorem case_0501 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .nearest true 359538626972463141629054847463408713596141135051689993197834953606314521560057077521179117265533756343080917907028764928468642653778928365536935093407075033972099821153102564152490980180778657888151737016910267884609166473806445896331617118664246696549595652408289446337476354361838599762500808052368249716736 1).toNatBits = 18442240474082181120 := by decide +kernel
#print axioms case_0501
theorem case_0502 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .towardZero true 359538626972463141629054847463408713596141135051689993197834953606314521560057077521179117265533756343080917907028764928468642653778928365536935093407075033972099821153102564152490980180778657888151737016910267884609166473806445896331617118664246696549595652408289446337476354361838599762500808052368249716736 1).toNatBits = 18442240474082181119 := by decide +kernel
#print axioms case_0502
theorem case_0503 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .up true 359538626972463141629054847463408713596141135051689993197834953606314521560057077521179117265533756343080917907028764928468642653778928365536935093407075033972099821153102564152490980180778657888151737016910267884609166473806445896331617118664246696549595652408289446337476354361838599762500808052368249716736 1).toNatBits = 18442240474082181119 := by decide +kernel
#print axioms case_0503
theorem case_0504 : (Model.Internal.Directed.roundRat FloatFormat.binary64 .down true 359538626972463141629054847463408713596141135051689993197834953606314521560057077521179117265533756343080917907028764928468642653778928365536935093407075033972099821153102564152490980180778657888151737016910267884609166473806445896331617118664246696549595652408289446337476354361838599762500808052368249716736 1).toNatBits = 18442240474082181120 := by decide +kernel
#print axioms case_0504
end RltPde001B
